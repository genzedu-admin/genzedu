/* GenZ Edu — Khung chương trình lớp 1
 * Căn cứ: Chương trình GDPT 2018 (Thông tư 32/2018/TT-BGDĐT).
 * Học kì là cách tổ chức nội dung tham khảo; phân phối cụ thể cần điều chỉnh theo kế hoạch giáo dục của nhà trường.
 * Nội dung bài học chi tiết sẽ được biên soạn và thẩm định riêng, không tự gán theo một bộ sách giáo khoa.
 */
(function(){
 const sections=[
  {title:"Bài học",desc:"Bài giảng, kiến thức trọng tâm, học liệu và hoạt động khám phá.",icon:"▤",nextTitle:"Bài học",nextDescription:"Chọn chủ đề để khám phá bài học của học kì."},
  {title:"Luyện tập",desc:"Bài tập thực hành và hoạt động tương tác gắn với nội dung đã học.",icon:"✎",nextTitle:"Luyện tập",nextDescription:"Các hoạt động luyện tập sẽ được sắp xếp theo chủ đề."},
  {title:"Ôn tập",desc:"Hệ thống hóa kiến thức và rèn luyện trước các đợt đánh giá.",icon:"▧",nextTitle:"Ôn tập",nextDescription:"Nội dung ôn tập theo chủ đề và toàn học kì."},
  {title:"Kiểm tra",desc:"Hoạt động đánh giá thường xuyên và định kì phù hợp với môn học.",icon:"☑",nextTitle:"Kiểm tra",nextDescription:"Các nội dung đánh giá được thiết kế phù hợp đặc thù môn học và quy định hiện hành."}
 ];
 const subjects=[
  ["Tiếng Việt","Phát triển nghe, nói, đọc, viết.", "📘",false],
  ["Toán","Hình thành tư duy và năng lực toán học ban đầu.","🧮",false],
  ["Đạo đức","Hình thành những chuẩn mực hành vi phù hợp lứa tuổi.","♡",false],
  ["Tự nhiên và Xã hội","Khám phá bản thân, gia đình, trường học và môi trường xung quanh.","🌱",false],
  ["Giáo dục thể chất","Phát triển vận động và thói quen rèn luyện sức khỏe.","⚽",false],
  ["Âm nhạc","Thành phần môn Nghệ thuật · Cảm thụ và thể hiện âm nhạc.","♫",false],
  ["Mĩ thuật","Thành phần môn Nghệ thuật · Cảm thụ và sáng tạo hình ảnh.","✿",false],
  ["Hoạt động trải nghiệm","Rèn luyện bản thân, kết nối cộng đồng và tìm hiểu môi trường.","✦",false],
  ["Ngoại ngữ 1","Môn tự chọn ở lớp 1, tùy điều kiện tổ chức của nhà trường.","文",true],
  ["Tiếng dân tộc thiểu số","Môn tự chọn theo nhu cầu và điều kiện tổ chức tại địa phương.","言",true]
 ];
 const semesters=["Học kì I","Học kì II"];
 const tvhk1=window.GENZEDU_TV1_HK1||null;
 const mathhk1=window.GENZEDU_TOAN1_HK1||null;
 const nodes=subjects.map(([name,description,icon,optional])=>({
  title:name,
  desc:(optional?"Môn học tự chọn · ":"Môn học / hoạt động giáo dục · ")+description,
  icon,
  kind:optional?"optional":"subject",
  nextTitle:"Chọn học kì",
  nextDescription:"Chọn học kì muốn học môn "+name+".",
  children:semesters.map((semester,index)=>{
   const isTv=name==="Tiếng Việt"&&index===0&&tvhk1;
   const isMath=name==="Toán"&&index===0&&mathhk1;
   const activeData=isTv?tvhk1:(isMath?mathhk1:null);
   const data=activeData?[activeData.learningTopics,activeData.practice,activeData.review,activeData.assessment]:null;
   return {
    title:semester,
    desc:"Nội dung "+name+" · "+(index===0?"Giai đoạn đầu năm học":"Giai đoạn cuối năm học"),
    icon:index===0?"Ⅰ":"Ⅱ",
    nextTitle:"Chọn khu vực học tập",
    nextDescription:"Mỗi bài học có đủ Bài học, Luyện tập, Ôn tập và Kiểm tra.",
    children:sections.map((section,sectionIndex)=>({
     ...section,
     emptyTitle:"Nội dung "+section.title.toLowerCase()+" đang được biên soạn",
     emptyDescription:"Nội dung sẽ được bổ sung theo yêu cầu cần đạt của Chương trình GDPT 2018.",
     children:data?data[sectionIndex]:[]
    }))
   };
  })
 }));
 window.GENZEDU_GRADE1={grade:1,program:"Chương trình giáo dục phổ thông 2018",note:"Học kì được phân chia theo khung tổ chức tham khảo; nhà trường có thể điều chỉnh tiến độ theo kế hoạch giáo dục.",subjects:nodes};
})();