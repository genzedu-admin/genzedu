/* GenZ Test navigation and role-aware tabs inside GenZ Edu. */
(() => {
 const staff=()=>!!(window.genzeduCurrentUserId&&(window.genzeduCurrentIsOwner===true||(window.genzeduCurrentApproved===true&&(window.genzeduCurrentIsTeacher===true||window.genzeduCurrentIsAdmin===true))));
 const views={student:document.getElementById("view-student"),exams:document.getElementById("view-exams"),teacher:document.getElementById("view-teacher")};
 function showTab(tab){const canManage=staff();if((tab==="exams"||tab==="teacher")&&!canManage)tab="student";Object.entries(views).forEach(([key,node])=>{if(node)node.hidden=key!==tab;});const nav=document.querySelector(".genztest-tabs");if(nav)nav.hidden=!canManage;document.querySelectorAll("[data-genztest-tab]").forEach(btn=>btn.classList.toggle("active",btn.dataset.genztestTab===tab));document.querySelectorAll("[data-genztest-staff]").forEach(btn=>btn.hidden=!canManage);}
 window.showGenZTestTab=showTab;document.querySelectorAll("[data-genztest-tab]").forEach(btn=>btn.addEventListener("click",()=>showTab(btn.dataset.genztestTab)));document.addEventListener("genzedu-user-changed",()=>showTab("student"));showTab("student");
})();
