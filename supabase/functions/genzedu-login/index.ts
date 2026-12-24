import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return new Response(JSON.stringify({ error: "Method not allowed" }), {
    status: 405, headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

  try {
    const { genz_id, password } = await req.json();
    const normalizedId = typeof genz_id === "string"
      ? genz_id.trim().toLowerCase()
      : "";

    if (!normalizedId || normalizedId.length > 50) {
      return new Response(JSON.stringify({ error: "GenZ ID đang trống hoặc quá dài." }), {
        status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    if (typeof password !== "string" || password.length < 1) {
      return new Response(JSON.stringify({ error: "Thầy chưa nhập mật khẩu." }), {
        status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const url = Deno.env.get("SUPABASE_URL")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const admin = createClient(url, serviceKey, { auth: { persistSession: false } });

    const { data: email, error: lookupError } = await admin
      .rpc("resolve_genzedu_login_email", { p_genz_id: normalizedId });

    if (lookupError || !email) {
      return new Response(JSON.stringify({ error: "GenZ ID hoặc mật khẩu không chính xác." }), {
        status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const authResponse = await fetch(`${url}/auth/v1/token?grant_type=password`, {
      method: "POST",
      headers: { "Content-Type": "application/json", apikey: anonKey },
      body: JSON.stringify({ email, password }),
    });
    const authData = await authResponse.json();

    if (!authResponse.ok) {
      return new Response(JSON.stringify({ error: "GenZ ID hoặc mật khẩu không chính xác." }), {
        status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    return new Response(JSON.stringify(authData), {
      status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (_error) {
    return new Response(JSON.stringify({ error: "Không thể đăng nhập lúc này. Vui lòng thử lại." }), {
      status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
