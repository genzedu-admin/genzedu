import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), {
  status, headers: { ...cors, "Content-Type": "application/json" },
});
function makeBaseId(fullName: string, className: string, accountType: string) {
  const normalized = fullName.normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    .replace(/đ/g, "d").replace(/Đ/g, "d").toLowerCase().trim();
  const parts = normalized.split(/\s+/).filter(Boolean);
  if (!parts.length) throw new Error("Thiếu họ tên.");
  const base = parts.length === 1 ? parts[0] : parts.slice(0, -1).map(x => x[0]).join("") + parts.at(-1);
  const cls = (className || "").toLowerCase().replace(/[^a-z0-9]/g, "");
  if (accountType === "learner" && !cls) throw new Error("Học sinh phải có mã lớp.");
  return (base + cls).slice(0, 40);
}
function randomPassword() {
  const bytes = crypto.getRandomValues(new Uint8Array(12));
  return "Gz@" + Array.from(bytes, b => (b % 36).toString(36)).join("") + "9!";
}
Deno.serve(async req => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);
  try {
    const url = Deno.env.get("SUPABASE_URL")!;
    const anon = Deno.env.get("SUPABASE_ANON_KEY")!;
    const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const authHeader = req.headers.get("Authorization") || "";
    const caller = createClient(url, anon, { global: { headers: { Authorization: authHeader } }, auth: { persistSession: false } });
    const { data: userData, error: userError } = await caller.auth.getUser();
    if (userError || !userData.user) return json({ error: "Vui lòng đăng nhập." }, 401);
    const admin = createClient(url, service, { auth: { persistSession: false } });
    if (!url || !anon || !service) return json({ error: "Thiếu cấu hình Supabase trong Edge Function. Hãy kiểm tra SUPABASE_URL, SUPABASE_ANON_KEY và SUPABASE_SERVICE_ROLE_KEY." }, 500);
    const { data: roles, error: roleError } = await admin.from("user_roles").select("role").eq("user_id", userData.user.id);
    if (roleError) return json({ error: "Không đọc được vai trò tài khoản từ user_roles: " + roleError.message }, 500);
    if (!roles?.some(x => ["founder", "admin"].includes(x.role))) return json({ error: "Tài khoản đăng nhập không có quyền Founder/Admin trong user_roles." , checked_user_id: userData.user.id, found_roles: (roles || []).map(x => x.role) }, 403);

    const body = await req.json();
    const accountType = String(body.account_type || "");
    if (!["learner", "teacher", "admin"].includes(accountType)) return json({ error: "Loại tài khoản không hợp lệ." }, 400);
    if (accountType === "admin" && !roles.some(x => x.role === "founder")) return json({ error: "Chỉ Founder mới được tạo tài khoản Quản trị viên." }, 403);
    const rows = Array.isArray(body.accounts) ? body.accounts : [];
    if (!rows.length || rows.length > 200) return json({ error: "Mỗi lần nhập từ 1 đến 200 tài khoản." }, 400);
    const created = [], failed = [];
    for (let i = 0; i < rows.length; i++) {
      const row = rows[i];
      try {
        const fullName = String(row.full_name || "").trim();
        const className = String(row.class_name || "").trim();
        const academicYear = String(row.academic_year || body.academic_year || "").trim();
        const email = String(row.email || "").trim().toLowerCase();
        if (!fullName || !email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) throw new Error("Cần họ tên và email hợp lệ.");
        const base = makeBaseId(fullName, className, accountType);
        const password = randomPassword();
        const { data, error } = await admin.auth.admin.createUser({
          email, password, email_confirm: true,
          user_metadata: { display_name: fullName, full_name: fullName, class_name: className || null, academic_year: academicYear || null, account_type: accountType, must_change_password: true }
        });
        if (error || !data.user) throw new Error(error?.message || "Không tạo được tài khoản.");
        const { error: roleInsertError } = await admin.from("user_roles").insert({
          user_id: data.user.id, role: accountType, assigned_by: userData.user.id
        });
        if (roleInsertError) {
          await admin.auth.admin.deleteUser(data.user.id);
          throw new Error("Tạo vai trò thất bại: " + roleInsertError.message);
        }
        const { error: approvalError } = await admin.from("profiles").update({
          approval_status: "approved",
          approved_at: new Date().toISOString(),
          approved_by: userData.user.id
        }).eq("id", data.user.id);
        if (approvalError) {
          await admin.auth.admin.deleteUser(data.user.id);
          throw new Error("Không thể kích hoạt tài khoản: " + approvalError.message);
        }
        const { data: profile } = await admin.from("profiles").select("genz_id").eq("id", data.user.id).maybeSingle();
        created.push({ full_name: fullName, class_name: className, academic_year: academicYear, email, genz_id: profile?.genz_id || base, temporary_password: password });
      } catch (e) { failed.push({ row: i + 1, full_name: String(row?.full_name || ""), error: e instanceof Error ? e.message : "Lỗi không xác định." }); }
    }
    return json({ created, failed });
  } catch (e) { console.error("genzedu-bulk-create error:", e); return json({ error: e instanceof Error ? e.message : "Không thể xử lý danh sách tài khoản." }, 500); }
});
