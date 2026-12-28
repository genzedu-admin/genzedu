/* GenZ Edu · Tiếng Việt lớp 1 · Học kì I
 * Nội dung xây dựng theo yêu cầu cần đạt GDPT 2018, không khóa vào một bộ SGK.
 * Âm mẫu sử dụng giọng tiếng Việt chuẩn, rõ ràng, phù hợp học sinh đầu cấp.
 */
(function(){
 const makeNode=(item,part)=>({title:item.title,desc:item.subtitle,content:item,initialPart:part||"lesson",children:[]});
 const intro={
  id:"tv1-hk1-lam-quen",
  title:"Chào em vào lớp 1",
  subtitle:"Em làm quen với trường lớp, tư thế học tập, nét viết và âm thanh tiếng Việt",
  duration:"12 tiết gợi ý · Điều chỉnh theo kế hoạch giáo dục của nhà trường",
  goals:["Nhận biết một số hình ảnh, hoạt động quen thuộc ở trường và lớp học.","Thực hiện được tư thế cơ bản khi đọc, viết, nói và nghe.","Nhận biết, gọi tên và bước đầu thực hành một số nét viết cơ bản.","Làm quen với chữ số, bảng chữ cái và dấu thanh; nghe và nhận biết âm theo hướng dẫn."],
  materials:["Tranh trường học, lớp học và đồ dùng học tập.","Bảng mẫu các nét viết cơ bản, bảng chữ cái và dấu thanh.","Bảng con, phấn hoặc bút chì, vở tập viết và thẻ hình."],
  audioRequired:true,
  audioNote:"Dùng giọng tiếng Việt tự nhiên, rõ ràng. Đọc từng yêu cầu hoặc tên gọi chậm, có khoảng nghỉ; không đọc thay phần học sinh cần tự thực hiện.",
  parts:{
   lesson:{label:"Bài học",sections:[
    {heading:"1. Em làm quen với trường lớp và bạn bè",body:["Quan sát tranh trường học. Em hãy chỉ và gọi tên những nơi em nhận ra: cổng trường, sân trường, lớp học, bàn ghế, bảng và góc học tập.","Cùng người lớn hoặc giáo viên trò chuyện: Em đến trường cùng ai? Em gặp những ai? Khi muốn làm quen với bạn, em có thể nói lời chào và giới thiệu tên mình.","Quan sát đồ dùng học tập: sách, vở, bút chì, thước kẻ, cặp sách. Nói tên từng đồ vật và nêu cách sử dụng, giữ gìn." ]},
    {heading:"2. Tư thế đọc, viết, nói và nghe",body:["Khi đọc: ngồi ngay ngắn, mắt nhìn sách ở khoảng cách phù hợp, tay giữ sách nhẹ nhàng.","Khi viết: ngồi thẳng lưng, không tì ngực vào bàn; hai chân đặt thoải mái; tay cầm bút vừa phải; tay còn lại giữ vở.","Khi nói: hướng lời nói đến người nghe, nói đủ nghe và rõ ràng.","Khi nghe: hướng sự chú ý về người nói, không nói chen; chờ đến lượt rồi mới chia sẻ." ]},
    {heading:"3. Làm quen với các nét viết cơ bản",body:["Quan sát mẫu nét thẳng, nét ngang, nét xiên, nét móc, nét cong và nét khuyết theo bảng hướng dẫn của giáo viên.","Dùng ngón tay viết nét trong không khí, sau đó viết trên bảng con hoặc vở theo mẫu. Điểm đặt bút và hướng đi của nét cần được giáo viên làm mẫu trực tiếp.","Không yêu cầu viết nhanh. Ưu tiên đúng tư thế, đúng hướng nét và sự thoải mái của bàn tay." ]},
    {heading:"4. Làm quen với chữ số, bảng chữ cái và dấu thanh",body:["Quan sát bảng chữ cái tiếng Việt. Nghe người hướng dẫn đọc tên chữ và chỉ vào chữ tương ứng. Đây là bước làm quen, chưa yêu cầu thuộc toàn bộ bảng chữ cái ngay.","Làm quen với các dấu thanh: ngang, huyền, sắc, hỏi, ngã, nặng. Quan sát kí hiệu và nghe tên dấu được đọc rõ ràng.","Nghe âm mẫu do giáo viên phát ra, sau đó chỉ vào thẻ hoặc hình tương ứng. Phân biệt tên chữ cái với âm đọc trong tiếng." ]},
    {heading:"5. Ôn luyện và vận dụng",body:["Chọn đúng đồ dùng theo yêu cầu nghe: “bút chì”, “quyển vở”, “thước kẻ”.","Tô hoặc viết lại một số nét theo mẫu. Nghỉ tay khi mỏi và điều chỉnh tư thế.","Trò chơi nghe – chỉ: người hướng dẫn đọc tên một chữ hoặc dấu thanh; học sinh tìm thẻ tương ứng.","Ở nhà, em kể cho người thân một điều thú vị về trường lớp và thực hành cất đồ dùng đúng chỗ."]}
   ],teacherNotes:["Tổ chức linh hoạt theo 12 tiết gợi ý trong kế hoạch dạy học; không coi đây là số tiết bắt buộc áp dụng cho mọi trường.","Không yêu cầu học sinh đọc thành thạo bảng chữ cái trước Bài 1. Phần này chỉ tạo cơ hội làm quen bằng quan sát, nghe và nhận biết.","Với học sinh thuận tay trái hoặc có khó khăn vận động tinh, điều chỉnh cách cầm bút và công cụ; không ép tư thế gây đau mỏi.","Âm thanh phải là tiếng Việt. Khi đọc tên chữ và dấu thanh, phát âm đúng tên gọi; khi luyện âm, đọc âm tương ứng, không thêm âm đệm không cần thiết."]},
   practice:{label:"Luyện tập",intro:"Em nghe yêu cầu hoặc nhờ người lớn đọc, sau đó thực hiện từng hoạt động.",exercises:[
    {type:"choice",question:"Khi viết, em nên ngồi như thế nào?",options:["Ngồi ngay ngắn, lưng tương đối thẳng","Nằm sát mặt bàn","Vừa đi vừa viết"],answer:0,explanation:"Tư thế ngồi phù hợp giúp em viết thoải mái và bảo vệ sức khỏe."},
    {type:"choice",question:"Khi bạn đang nói, em nên làm gì?",options:["Nói chen thật to","Chú ý lắng nghe và chờ đến lượt","Quay đi chỗ khác"],answer:1,explanation:"Lắng nghe và chờ đến lượt là cách giao tiếp lịch sự."},
    {type:"choice",question:"Đồ dùng nào dùng để viết?",options:["Bút chì","Cốc uống nước","Quả bóng"],answer:0,explanation:"Bút chì là đồ dùng học tập để viết hoặc vẽ."},
    {type:"speak",question:"Em hãy nói lời chào và giới thiệu tên mình với một người bạn.",sample:"Ví dụ: Chào bạn! Mình tên là An.",explanation:"Em có thể giới thiệu bằng lời của mình, nói rõ ràng và tự nhiên."},
    {type:"practice",question:"Thực hành viết ba nét theo mẫu giáo viên hướng dẫn: nét thẳng, nét ngang và nét cong.",sample:"Người lớn quan sát tư thế, điểm đặt bút và hướng đi của nét.",explanation:"Mỗi nét cần được làm mẫu trực tiếp; không chấm tốc độ viết."}
   ]},
   review:{label:"Ôn tập",summary:["Em biết một số nơi và đồ dùng quen thuộc ở trường.","Em thực hiện tư thế phù hợp khi đọc, viết, nói và nghe.","Em bước đầu nhận biết một số nét viết, chữ cái và dấu thanh.","Em biết chào hỏi, lắng nghe và giữ gìn đồ dùng học tập."],activities:[
    {question:"Em hãy kể tên hai đồ dùng học tập và cách giữ gìn chúng.",expected:"Nêu được hai đồ dùng phù hợp và một cách giữ gìn, ví dụ cất bút vào hộp."},
    {question:"Em hãy làm mẫu tư thế ngồi viết.",expected:"Ngồi ngay ngắn, giữ vở, cầm bút phù hợp; được phép điều chỉnh theo nhu cầu cá nhân."},
    {question:"Khi nghe người khác nói, em cần làm gì?",expected:"Chú ý lắng nghe, không nói chen và chờ đến lượt."}
   ],memory:"Tư thế đúng – Lắng nghe – Nét viết – Chữ và dấu thanh."},
   assessment:{label:"Kiểm tra",intro:"Đánh giá qua quan sát và thực hành. Có thể chia thành nhiều lượt ngắn; không gây áp lực cho học sinh.",tasks:[
    {name:"Nhận biết trường lớp",prompt:"Chỉ và gọi tên hai địa điểm hoặc đồ dùng trong tranh trường học.",criteria:"Chỉ đúng và gọi tên được ít nhất hai hình ảnh.",points:1},
    {name:"Tư thế học tập",prompt:"Làm mẫu tư thế đọc hoặc viết.",criteria:"Thực hiện được tư thế cơ bản, có thể cần một lời nhắc.",points:1},
    {name:"Nét viết",prompt:"Viết hoặc tô theo mẫu hai nét đã học.",criteria:"Đi theo hướng nét cơ bản; không đánh giá tốc độ.",points:1},
    {name:"Giao tiếp",prompt:"Chào hỏi hoặc lắng nghe một lượt trao đổi ngắn.",criteria:"Biết chào hỏi hoặc chú ý lắng nghe, chờ lượt.",points:1}
   ],rubric:[{range:"4 điểm",level:"Thực hiện vững",description:"Hoàn thành các nhiệm vụ độc lập hoặc chỉ cần nhắc nhẹ."},{range:"2–3 điểm",level:"Đang hình thành",description:"Hoàn thành phần lớn nhiệm vụ khi có hướng dẫn."},{range:"0–1 điểm",level:"Cần thêm cơ hội luyện tập",description:"Tiếp tục làm mẫu, chia nhỏ nhiệm vụ và quan sát lại."}],feedback:"Ghi nhận sự mạnh dạn và cố gắng. Cho học sinh thêm thời gian thực hành; không so sánh nét viết hoặc tốc độ giữa các em."}
  }
 };
 const lesson1={
  id:"tv1-hk1-bai-1",title:"Bài 1. A a",subtitle:"Nhận biết, đọc và viết chữ a",duration:"2 tiết gợi ý · Điều chỉnh theo kế hoạch giáo dục",
  goals:["Nhận biết chữ a in thường và chữ A in hoa trong mẫu học tập.","Đọc đúng âm a theo hướng dẫn; phân biệt âm với tên chữ cái.","Nhận ra âm a trong một số tiếng quen thuộc và tranh minh họa.","Tô, viết được chữ a theo mẫu ở mức độ phù hợp."],
  materials:["Thẻ chữ a, A; tranh hoặc vật thật có tiếng chứa âm a.","Bảng con, phấn hoặc bút chì; mẫu quy trình viết chữ a.","Âm thanh mẫu tiếng Việt đọc âm a và từ minh họa."],
  audioRequired:true,audioItems:[{label:"Âm a",text:"a",audioSrc:"assets/audio/grade-1/tieng-viet/hk1/bai-01/am-a.wav"},{label:"Tiếng ba",text:"ba",audioSrc:"assets/audio/grade-1/tieng-viet/hk1/bai-01/tieng-ba.wav"},{label:"Tiếng cà",text:"cà",audioSrc:"assets/audio/grade-1/tieng-viet/hk1/bai-01/tieng-ca.wav"}],
  parts:{
   lesson:{label:"Bài học",sections:[
    {heading:"1. Khởi động – Quan sát và nghe",body:["Quan sát tranh mở đầu bài học trong sách. Nói tên sự vật mà em nhận ra; người hướng dẫn giúp em chú ý đến tiếng có âm a.","Nghe âm mẫu “a”. Quan sát miệng người đọc: mở miệng tự nhiên, phát âm rõ và ngắn gọn. Em nghe lại rồi thử đọc theo.","Lưu ý: âm a là âm đọc; chữ a là kí hiệu dùng để ghi âm đó. Không đọc tên chữ cái thay cho âm khi đang luyện phát âm."]},
    {heading:"2. Nhận biết chữ a, A",body:["Quan sát hai dạng chữ: a in thường và A in hoa. Hai chữ có hình dạng khác nhau nhưng cùng dùng để ghi âm a.","Tìm chữ a trong thẻ chữ hoặc dòng chữ do giáo viên chuẩn bị. Chỉ vào chữ khi nghe yêu cầu “chữ a”.","Nghe lại âm mẫu và đọc theo từng lượt: giáo viên đọc – cả lớp đọc – cá nhân đọc. Không kéo dài hoặc thêm âm ở cuối."]},
    {heading:"3. Nhận biết âm a trong tiếng",body:["Nghe các tiếng mẫu theo nội dung bài và quan sát tranh. Chú ý tiếng nào có âm a.","Đọc mẫu tiếng đơn giản có âm a, chẳng hạn “ba”, “cà”, theo đúng nội dung học liệu được giáo viên chọn. Tách tiếng thành âm khi có hướng dẫn.","Nói tên một sự vật quen thuộc có âm a trong tiếng. Chấp nhận từ phù hợp với trải nghiệm của học sinh."]},
    {heading:"4. Tập tô và viết chữ a",body:["Quan sát mẫu chữ a và nghe hướng dẫn điểm đặt bút, hướng đi của nét theo mẫu chữ trong sách.","Dùng ngón tay viết chữ a trên mặt bàn hoặc trong không khí; sau đó tô và viết trên bảng con, vở.","Viết chậm, đúng quy trình; giữ vở ngay ngắn và không ấn bút quá mạnh. Giáo viên làm mẫu theo đúng mẫu chữ quy định."]},
    {heading:"5. Em vận dụng",body:["Tìm chữ a trong thẻ chữ hoặc đoạn chữ ngắn do người lớn chuẩn bị.","Nghe âm a rồi chỉ đúng chữ a; sau đó tự đọc âm a một lần.","Quan sát tranh và nói tên một hình ảnh có tiếng chứa âm a."]}
   ],teacherNotes:["Giáo viên lựa chọn tranh và từ ngữ gần gũi, phù hợp yêu cầu cần đạt; không phụ thuộc hình thức trình bày của một bộ sách.","Dùng âm thanh giọng Việt đọc âm /a/ ngắn, rõ; không đọc thành “ây” hoặc đọc tên chữ theo kiểu đánh vần.","Không đưa các chữ hoặc vần chưa học vào nhiệm vụ bắt buộc. Có thể chấp nhận ví dụ mở rộng nếu giáo viên giải thích rõ."]},
   practice:{label:"Luyện tập",intro:"Em nghe âm mẫu, quan sát chữ và làm từng bài. Có thể phát lại âm thanh.",exercises:[
    {type:"choice",question:"Chữ nào ghi âm a?",options:["a","o","e"],answer:0,explanation:"Đúng rồi, chữ a ghi âm a."},
    {type:"choice",question:"Đâu là chữ A in hoa?",options:["a","A","e"],answer:1,explanation:"A là dạng chữ in hoa; a là dạng chữ in thường."},
    {type:"choice",question:"Khi nghe âm “a”, em chọn chữ nào?",options:["a","i","u"],answer:0,explanation:"Em nghe âm a và chọn chữ a tương ứng."},
    {type:"speak",question:"Em hãy nghe âm mẫu rồi đọc lại âm a ba lần, mỗi lần cách nhau một nhịp.",sample:"Âm mẫu: a · a · a",explanation:"Đọc rõ, tự nhiên; không cần đọc thật to hoặc thật nhanh."},
    {type:"practice",question:"Em hãy tô và viết chữ a theo mẫu trong vở hoặc trên bảng con.",sample:"Người lớn quan sát điểm đặt bút và chiều đi của nét theo mẫu.",explanation:"Luyện viết đúng mẫu trước khi tăng số lần viết."}
   ]},
   review:{label:"Ôn tập",summary:["Chữ a in thường và A in hoa cùng ghi âm a.","Khi luyện đọc, em phát âm âm a rõ ràng, không thêm âm cuối.","Em nhận biết chữ a trong thẻ chữ và tiếng quen thuộc.","Em tô, viết chữ a theo mẫu."],activities:[
    {question:"Hãy tìm chữ a trong ba thẻ a, o, e.",expected:"Chọn thẻ a."},
    {question:"Nghe âm mẫu và đọc lại âm a.",expected:"Đọc đúng âm a, rõ và tự nhiên."},
    {question:"Hãy viết chữ a một dòng ngắn theo mẫu.",expected:"Viết theo đúng mẫu chữ, giữ tư thế phù hợp."}
   ],memory:"Nghe âm a – Nhìn chữ a – Đọc a – Viết a."},
   assessment:{label:"Kiểm tra",intro:"Đánh giá ngắn sau bài học; có thể cho học sinh nghe lại âm mẫu.",tasks:[
    {name:"Nhận diện chữ",prompt:"Chọn chữ a trong nhóm thẻ chữ.",criteria:"Chọn đúng chữ a.",points:1},
    {name:"Đọc âm",prompt:"Đọc âm a sau khi nghe mẫu.",criteria:"Phát âm gần đúng và rõ; giáo viên ghi nhận mức độ tiến bộ.",points:1},
    {name:"Nhận biết trong tiếng",prompt:"Nghe một tiếng quen thuộc có âm a và chỉ thẻ chữ a khi được yêu cầu.",criteria:"Nhận ra âm a với hỗ trợ phù hợp.",points:1},
    {name:"Viết chữ",prompt:"Tô hoặc viết chữ a theo mẫu.",criteria:"Thực hiện đúng hướng nét cơ bản, không đánh giá tốc độ.",points:1}
   ],rubric:[{range:"4 điểm",level:"Hoàn thành tốt",description:"Nhận diện, đọc và viết chữ a khá độc lập."},{range:"2–3 điểm",level:"Hoàn thành",description:"Thực hiện được phần lớn nhiệm vụ khi có gợi ý."},{range:"0–1 điểm",level:"Cần luyện thêm",description:"Cần nghe mẫu, quan sát mẫu và luyện từng thao tác ngắn."}],feedback:"Khen học sinh khi nhận diện và đọc đúng âm. Nếu phát âm chưa rõ, cho nghe mẫu chậm và đọc lại trong thời gian ngắn."}
  }
 };
 const lesson2={
  id:"tv1-hk1-bai-2",title:"Bài 2. B b, dấu huyền",subtitle:"Nhận biết âm b, chữ b và dấu huyền",duration:"2 tiết gợi ý · Điều chỉnh theo kế hoạch giáo dục",
  goals:["Nhận biết chữ b in thường và B in hoa.","Phát âm đúng âm b theo mẫu; phân biệt âm b với âm a đã học.","Nhận biết dấu huyền và đọc đúng một số tiếng mẫu có dấu huyền.","Tô, viết chữ b và thực hành đọc tiếng đơn giản theo bài."],
  materials:["Thẻ chữ a, A, b, B và thẻ dấu huyền.","Tranh, từ ngữ minh họa trong bài; bảng con và vở tập viết.","Âm thanh tiếng Việt mẫu đọc âm b, tiếng ba và tiếng có dấu huyền trong sách."],
  audioRequired:true,audioItems:[{label:"Âm b",text:"b"},{label:"Tiếng ba",text:"ba"},{label:"Tiếng bà",text:"bà"}],
  parts:{
   lesson:{label:"Bài học",sections:[
    {heading:"1. Ôn âm a và làm quen âm b",body:["Nghe lại âm a và đọc theo. Tìm chữ a trong thẻ chữ đã học.","Quan sát chữ b in thường và B in hoa. Nghe âm mẫu b; chú ý phát âm ngắn, rõ, có sự bật nhẹ của môi.","Phân biệt âm b với âm a: nghe từng âm, quan sát khẩu hình và chỉ đúng thẻ chữ tương ứng."]},
    {heading:"2. Nhận biết chữ b trong tiếng",body:["Quan sát tiếng mẫu “ba”. Nghe người hướng dẫn đọc chậm tiếng ba, sau đó đọc lại theo mẫu.","Nhận biết tiếng ba có âm b đứng đầu và âm a đứng sau. Chỉ thực hiện thao tác phân tích khi giáo viên hướng dẫn; không yêu cầu học sinh giải thích thuật ngữ phức tạp.","Tìm chữ b trong thẻ hoặc từ mẫu có chứa âm b."]},
    {heading:"3. Làm quen dấu huyền",body:["Quan sát dấu huyền ( ̀ ) và nghe người hướng dẫn gọi tên dấu.","So sánh hai tiếng mẫu “ba” và “bà”. Nghe sự khác nhau về thanh điệu; đọc theo mẫu tiếng Việt chuẩn.","Dấu huyền được đặt trên chữ ghi âm chính của tiếng theo quy tắc chính tả. Ở giai đoạn này, ưu tiên nghe, nhận biết và đọc đúng tiếng mẫu."]},
    {heading:"4. Tập tô và viết chữ b",body:["Quan sát mẫu chữ b trong sách. Giáo viên làm mẫu điểm đặt bút, chiều đi của nét và độ cao chữ.","Tô chữ b bằng ngón tay, sau đó viết trên bảng con hoặc vở. So sánh sản phẩm với mẫu, sửa nhẹ nhàng nếu cần.","Luyện viết chữ B in hoa ở hoạt động nhận biết nếu học liệu yêu cầu; trọng tâm viết theo mẫu của bài."]},
    {heading:"5. Đọc và vận dụng",body:["Nghe – đọc lại các tiếng mẫu có âm b và tiếng mang dấu huyền trong bài.","Chọn đúng thẻ chữ b khi nghe âm b; chọn đúng tiếng khi nghe mẫu ba/bà.","Nói một câu ngắn có sử dụng từ quen thuộc đã học, với sự hỗ trợ của giáo viên."]}
   ],teacherNotes:["Lựa chọn từ khóa và tranh minh họa phù hợp vốn từ của học sinh; kiểm tra tính chính xác của âm mẫu trước khi sử dụng.","Âm b là phụ âm tắc môi; bản ghi âm cần thể hiện âm vị, không đọc tên chữ là “bê” khi yêu cầu học sinh phát âm âm b.","Khi đọc tiếng “bà”, đọc trọn tiếng với thanh huyền tự nhiên; không tách thành âm rời rạc làm sai ngữ điệu.","Không dùng giọng đọc tiếng Anh hoặc giọng tổng hợp ngoại ngữ."]},
   practice:{label:"Luyện tập",intro:"Em nghe mẫu tiếng Việt và chọn thẻ chữ hoặc tiếng phù hợp.",exercises:[
    {type:"choice",question:"Chữ nào ghi âm b?",options:["b","a","e"],answer:0,explanation:"Chữ b ghi âm b."},
    {type:"choice",question:"Đâu là chữ B in hoa?",options:["b","B","a"],answer:1,explanation:"B là chữ in hoa; b là chữ in thường."},
    {type:"choice",question:"Tiếng nào có dấu huyền?",options:["ba","bà","bé"],answer:1,explanation:"Tiếng bà mang dấu huyền."},
    {type:"speak",question:"Nghe mẫu và đọc lại hai tiếng ba – bà. Em chú ý sự khác nhau của thanh điệu.",sample:"Mẫu đọc: ba · bà",explanation:"Đọc trọn tiếng, không kéo dài tùy tiện; nghe lại để tự điều chỉnh."},
    {type:"practice",question:"Em hãy viết chữ b theo mẫu và khoanh dấu huyền trong tiếng bà.",sample:"Hoàn thành khi chữ b theo mẫu và em chỉ đúng dấu huyền.",explanation:"Có thể dùng thẻ chữ rời nếu học sinh chưa viết thành thạo."}
   ]},
   review:{label:"Ôn tập",summary:["Chữ b in thường và B in hoa ghi âm b.","Âm b khác âm a; cần nghe mẫu và phát âm đúng.","Dấu huyền là một trong các dấu thanh tiếng Việt.","Ba và bà khác nhau ở dấu thanh."],activities:[
    {question:"Nghe âm b và chọn thẻ chữ đúng.",expected:"Chọn chữ b."},
    {question:"Chỉ dấu huyền trong tiếng bà.",expected:"Chỉ dấu huyền đặt trên chữ a."},
    {question:"Đọc lại ba và bà theo mẫu.",expected:"Đọc phân biệt được tiếng không dấu và tiếng mang dấu huyền."}
   ],memory:"Âm b – Chữ b – Dấu huyền – Đọc ba, bà."},
   assessment:{label:"Kiểm tra",intro:"Đánh giá khả năng nhận diện, nghe và đọc; cho phép học sinh nghe lại mẫu.",tasks:[
    {name:"Nhận diện chữ b",prompt:"Chọn chữ b trong nhóm thẻ.",criteria:"Chọn đúng chữ b.",points:1},
    {name:"Đọc âm b",prompt:"Nghe và đọc lại âm b.",criteria:"Phát âm đúng đặc trưng âm b ở mức phù hợp lứa tuổi.",points:1},
    {name:"Nhận biết dấu huyền",prompt:"Chỉ dấu huyền trong tiếng bà.",criteria:"Chỉ đúng dấu huyền.",points:1},
    {name:"Đọc tiếng",prompt:"Đọc ba và bà theo mẫu.",criteria:"Đọc được tiếng và bước đầu phân biệt thanh điệu.",points:1}
   ],rubric:[{range:"4 điểm",level:"Hoàn thành tốt",description:"Nhận diện chữ, âm, dấu và đọc tiếng khá độc lập."},{range:"2–3 điểm",level:"Hoàn thành",description:"Hoàn thành phần lớn nhiệm vụ với một vài gợi ý."},{range:"0–1 điểm",level:"Cần luyện thêm",description:"Cần nghe lại mẫu và luyện nhận diện từng yếu tố."}],feedback:"Khuyến khích học sinh nghe – nhắc lại từng tiếng. Không chê bai khi nhầm thanh; cho nghe mẫu đối chiếu nhiều lần."}
  }
 };
 const lesson3={
  id:"tv1-hk1-bai-3",title:"Bài 3. C c, dấu sắc",subtitle:"Nhận biết âm c, chữ c và dấu sắc",duration:"2 tiết gợi ý · Điều chỉnh theo kế hoạch giáo dục",
  goals:["Nhận biết chữ c in thường và C in hoa.","Nghe và phát âm đúng âm c theo mẫu.","Nhận biết dấu sắc và phân biệt tiếng có dấu sắc với tiếng không dấu.","Đọc, viết và nhận diện các tiếng mẫu có âm c theo nội dung bài."],
  materials:["Thẻ chữ a, b, c và chữ in hoa tương ứng; thẻ dấu sắc.","Tranh và tiếng mẫu trong sách; bảng con, vở tập viết.","Âm thanh tiếng Việt đọc âm c và tiếng mẫu."],
  audioRequired:true,audioItems:[{label:"Âm c",text:"c"},{label:"Tiếng ca",text:"ca"},{label:"Tiếng cá",text:"cá"}],
  parts:{
   lesson:{label:"Bài học",sections:[
    {heading:"1. Ôn tập và giới thiệu âm c",body:["Ôn nhanh âm a, b và chữ tương ứng bằng thẻ chữ.","Quan sát chữ c in thường và C in hoa. Nghe âm mẫu c; chú ý âm bật ở đầu lưỡi, không đọc tên chữ là “xê” khi đang luyện âm.","Đọc theo mẫu: giáo viên đọc – học sinh nghe – học sinh đọc lại."]},
    {heading:"2. Nhận biết tiếng có âm c",body:["Quan sát tranh và tiếng mẫu trong sách. Nghe tiếng “ca”, nhận biết âm c đứng đầu tiếng.","Tìm chữ c trong thẻ chữ và chỉ vào chữ khi nghe yêu cầu.","Ghép thẻ c với thẻ a để tạo tiếng ca theo hướng dẫn. Đọc liền tiếng, không ngắt rời từng chữ."]},
    {heading:"3. Làm quen dấu sắc",body:["Quan sát dấu sắc ( ́ ) và nghe tên dấu được đọc bằng tiếng Việt.","Nghe và so sánh tiếng mẫu “ca” – “cá”. Nhận biết dấu sắc trong tiếng cá.","Đọc tiếng cá với thanh sắc rõ, tự nhiên; không hét hoặc nhấn giọng quá mức."]},
    {heading:"4. Tập tô và viết chữ c",body:["Quan sát mẫu chữ c và nghe hướng dẫn điểm đặt bút, chiều đi của nét cong.","Tô bằng ngón tay, viết trên bảng con rồi viết vào vở theo mẫu.","Đối chiếu chữ viết với mẫu; sửa hướng nét nhẹ nhàng."]},
    {heading:"5. Luyện đọc và vận dụng",body:["Nghe và đọc lại âm c, tiếng ca và cá theo học liệu của bài.","Chọn đúng thẻ chữ c khi nghe âm; chọn tiếng phù hợp khi nghe mẫu.","Tìm một tiếng quen thuộc có âm c theo vốn từ của học sinh và chia sẻ với lớp."]}
   ],teacherNotes:["Lựa chọn tiếng mẫu quen thuộc, đúng chính tả và phù hợp với tiến trình âm – chữ đã học.","Phân biệt âm c trong bài với tên chữ cái “xê”; chỉ dùng tên chữ khi hoạt động yêu cầu gọi tên chữ.","Đọc tiếng mang dấu sắc bằng giọng tiếng Việt tự nhiên, không cường điệu cao độ.","Không mở rộng sang các quy tắc c/k/q ở giai đoạn này nếu chưa được sách và tiến trình dạy học giới thiệu."]},
   practice:{label:"Luyện tập",intro:"Em nghe âm và tiếng mẫu, sau đó chọn chữ hoặc dấu phù hợp.",exercises:[
    {type:"choice",question:"Chữ nào ghi âm c?",options:["c","b","a"],answer:0,explanation:"Chữ c ghi âm c."},
    {type:"choice",question:"Tiếng nào có dấu sắc?",options:["ca","cá","bà"],answer:1,explanation:"Tiếng cá mang dấu sắc."},
    {type:"choice",question:"Muốn ghép tiếng ca, em chọn hai chữ nào?",options:["c và a","b và a","a và e"],answer:0,explanation:"Ghép c với a được tiếng ca."},
    {type:"speak",question:"Nghe và đọc lại: ca – cá. Em chú ý dấu sắc ở tiếng cá.",sample:"Mẫu đọc: ca · cá",explanation:"Nghe lại mẫu, sau đó đọc từng tiếng rõ ràng."},
    {type:"practice",question:"Em hãy viết chữ c theo mẫu và tìm dấu sắc trong tiếng cá.",sample:"Chỉ đúng dấu sắc phía trên chữ a.",explanation:"Có thể dùng thẻ tiếng cá để học sinh quan sát và chỉ dấu."}
   ]},
   review:{label:"Ôn tập",summary:["Chữ c ghi âm c.","Có thể ghép c với a để tạo tiếng ca.","Dấu sắc xuất hiện trong tiếng cá.","Ca và cá khác nhau ở dấu thanh."],activities:[
    {question:"Chọn chữ c trong các thẻ a, b, c.",expected:"Chọn chữ c."},
    {question:"Chỉ dấu sắc trong tiếng cá.",expected:"Chỉ đúng dấu sắc trên chữ a."},
    {question:"Đọc lại ca và cá theo mẫu.",expected:"Đọc được hai tiếng và nhận ra sự khác nhau về thanh."}
   ],memory:"Âm c – Chữ c – Dấu sắc – Đọc ca, cá."},
   assessment:{label:"Kiểm tra",intro:"Đánh giá qua nghe, nhận diện và thực hành; có thể cho nghe lại âm mẫu.",tasks:[
    {name:"Nhận diện chữ",prompt:"Chọn chữ c trong nhóm thẻ.",criteria:"Chọn đúng chữ c.",points:1},
    {name:"Phát âm",prompt:"Nghe và đọc lại âm c.",criteria:"Phát âm đúng theo mẫu ở mức phù hợp.",points:1},
    {name:"Nhận biết dấu sắc",prompt:"Chỉ dấu sắc trong tiếng cá.",criteria:"Chỉ đúng dấu sắc.",points:1},
    {name:"Đọc tiếng",prompt:"Đọc ca và cá.",criteria:"Đọc được tiếng và nhận ra thanh sắc.",points:1}
   ],rubric:[{range:"4 điểm",level:"Hoàn thành tốt",description:"Nhận diện và đọc các nội dung chính khá độc lập."},{range:"2–3 điểm",level:"Hoàn thành",description:"Thực hiện được phần lớn nhiệm vụ với gợi ý."},{range:"0–1 điểm",level:"Cần luyện thêm",description:"Cần ôn âm c, dấu sắc và luyện đọc lại theo mẫu."}],feedback:"Động viên học sinh khi nghe và phát âm. Có thể quay lại phần nghe mẫu và luyện tập ngắn mỗi lần."}
  }
 };
 const lesson4={"id":"tv1-hk1-bai-4","title":"Bài 4. D d, Đ đ","subtitle":"Nhận biết, phân biệt âm d và âm đ; đọc và viết chữ d, đ","duration":"2 tiết gợi ý · Điều chỉnh theo kế hoạch giáo dục","goals":["Nhận biết chữ d, đ in thường và D, Đ in hoa.","Nghe và phát âm đúng âm d, âm đ theo mẫu tiếng Việt.","Phân biệt được hai âm qua nghe, quan sát và các tiếng mẫu phù hợp.","Nhận diện, đọc và viết được chữ d, đ theo mẫu."],"materials":["Thẻ chữ d, D, đ, Đ và các thẻ chữ đã học.","Tranh minh họa các tiếng quen thuộc có âm d hoặc âm đ.","Bảng con, vở tập viết và âm mẫu tiếng Việt."],"audioRequired":true,"audioItems":[{"label":"Âm d","text":"d"},{"label":"Âm đ","text":"đ"},{"label":"Tiếng da","text":"da"},{"label":"Tiếng đa","text":"đa"}],"parts":{"lesson":{"label":"Bài học","sections":[{"heading":"1. Ôn tập và làm quen chữ d, đ","body":["Ôn lại các chữ a, b, c bằng thẻ chữ; nghe âm mẫu và chỉ đúng chữ tương ứng.","Quan sát chữ d và chữ đ. Chú ý chữ đ có thêm nét ngang ở thân chữ so với chữ d.","Nghe lần lượt âm d và âm đ do người hướng dẫn phát mẫu. Không đọc tên chữ cái thay cho âm khi luyện phát âm."]},{"heading":"2. Nhận biết và phân biệt âm d, âm đ","body":["Nghe âm mẫu từng âm, sau đó nhắc lại. Giáo viên phát âm chậm, rõ, tự nhiên theo giọng tiếng Việt.","Quan sát khẩu hình và cảm nhận cách phát âm; thực hành phân biệt hai âm qua nghe – nhắc lại – chọn thẻ chữ.","Luyện theo cặp âm d – đ, đổi thứ tự âm để học sinh không chỉ ghi nhớ theo vị trí."]},{"heading":"3. Đọc tiếng có âm d, đ","body":["Quan sát các tiếng mẫu da, đa. Nghe người hướng dẫn đọc trọn tiếng rồi đọc lại.","Nhận biết âm đầu trong mỗi tiếng: da bắt đầu bằng d; đa bắt đầu bằng đ.","Ghép thẻ chữ với phần vần đã học để tạo tiếng mẫu. Đọc liền tiếng, không ngắt rời từng âm."]},{"heading":"4. Tập tô và viết chữ d, đ","body":["Quan sát mẫu chữ d, đ. Giáo viên làm mẫu điểm đặt bút, chiều đi của nét và độ cao chữ.","Tô chữ bằng ngón tay trong không khí, sau đó viết trên bảng con hoặc vở.","So sánh hai chữ: chữ đ có thêm nét ngang. Luyện viết chậm, đúng mẫu, không chạy theo tốc độ."]},{"heading":"5. Em vận dụng","body":["Nghe âm d hoặc đ và chọn đúng thẻ chữ.","Quan sát tranh, gọi tên sự vật có tiếng chứa âm d hoặc đ trong vốn từ quen thuộc.","Đọc lại các tiếng mẫu đã học và viết mỗi chữ theo mẫu."]}],"teacherNotes":["Âm d có cách phát âm khác nhau theo vùng miền; sử dụng một giọng đọc mẫu nhất quán trong cùng học liệu và không coi biến thể vùng miền hợp chuẩn là lỗi.","Phân biệt âm d và đ bằng mẫu phát âm tiếng Việt rõ ràng; không đọc tên chữ “dê”, “đê” khi yêu cầu đọc âm.","Chỉ dùng tiếng mẫu có cấu tạo phù hợp với các âm, vần đã được giới thiệu; không đưa kiến thức chính tả nâng cao thành yêu cầu bắt buộc."]},"practice":{"label":"Luyện tập","intro":"Nghe âm mẫu, quan sát chữ và thực hiện từng nhiệm vụ.","exercises":[{"type":"choice","question":"Chữ nào có thêm nét ngang so với chữ d?","options":["đ","a","b"],"answer":0,"explanation":"Chữ đ có thêm nét ngang so với chữ d."},{"type":"choice","question":"Tiếng da bắt đầu bằng chữ nào?","options":["d","đ","b"],"answer":0,"explanation":"Tiếng da bắt đầu bằng chữ d."},{"type":"choice","question":"Tiếng đa bắt đầu bằng chữ nào?","options":["d","đ","c"],"answer":1,"explanation":"Tiếng đa bắt đầu bằng chữ đ."},{"type":"speak","question":"Nghe âm mẫu d – đ và đọc lại từng âm, sau đó đọc da – đa.","sample":"Mẫu: d · đ · da · đa","explanation":"Đọc rõ, tự nhiên; nghe lại mẫu nếu cần."},{"type":"practice","question":"Viết chữ d và chữ đ theo mẫu; chỉ ra nét ngang ở chữ đ.","sample":"Viết được hai chữ và nhận ra nét ngang của chữ đ.","explanation":"Có thể dùng thẻ chữ để so sánh trước khi viết."}]},"review":{"label":"Ôn tập","summary":["Chữ d và đ là hai chữ khác nhau.","Chữ đ có thêm nét ngang so với chữ d.","Da bắt đầu bằng d; đa bắt đầu bằng đ.","Cần nghe âm mẫu tiếng Việt và đọc rõ từng tiếng."],"activities":[{"question":"Xếp thẻ chữ d và đ cạnh nhau, chỉ ra điểm khác nhau.","expected":"Nhận ra nét ngang ở chữ đ."},{"question":"Chọn chữ đầu đúng cho tiếng da và đa.","expected":"da – d; đa – đ."},{"question":"Đọc lại hai tiếng da – đa theo mẫu.","expected":"Đọc rõ hai tiếng và phân biệt âm đầu."}],"memory":"Nhìn chữ – Nghe âm – Phân biệt d, đ – Đọc tiếng."},"assessment":{"label":"Kiểm tra","intro":"Đánh giá qua nghe, nhận diện, đọc và viết; cho phép nghe lại mẫu.","tasks":[{"name":"Nhận diện chữ","prompt":"Chọn đúng chữ d và đ trong nhóm thẻ.","criteria":"Chọn đúng cả hai chữ.","points":1},{"name":"Phân biệt âm","prompt":"Nghe âm mẫu và chọn thẻ chữ tương ứng.","criteria":"Phân biệt được âm d và âm đ theo giọng mẫu.","points":1},{"name":"Đọc tiếng","prompt":"Đọc da và đa theo mẫu.","criteria":"Đọc được tiếng và nhận ra âm đầu.","points":1},{"name":"Viết chữ","prompt":"Viết d và đ theo mẫu.","criteria":"Viết được hình dạng cơ bản, nhận ra nét ngang của đ.","points":1}],"rubric":[{"range":"4 điểm","level":"Hoàn thành tốt","description":"Nhận diện, phân biệt, đọc và viết khá độc lập."},{"range":"2–3 điểm","level":"Hoàn thành","description":"Thực hiện phần lớn nhiệm vụ với gợi ý."},{"range":"0–1 điểm","level":"Cần luyện thêm","description":"Cần nghe lại âm mẫu và luyện từng chữ, từng tiếng."}],"feedback":"Ghi nhận nỗ lực phân biệt âm. Nếu học sinh nhầm, cho nghe hai âm riêng biệt rồi đối chiếu lại bằng thẻ chữ."}}};
 const lessons=[intro,lesson1,lesson2,lesson3,lesson4];
 const topics=lessons.map((item,i)=>({title:item.title,desc:item.subtitle,children:[makeNode(item,"lesson")]}));
 window.GENZEDU_TV1_HK1={
  subject:"Tiếng Việt",grade:1,semester:"Học kì I",curriculum:"Chương trình GDPT 2018",
  note:"Học liệu được xây dựng theo yêu cầu cần đạt của chương trình GDPT 2018, không khóa vào một bộ sách giáo khoa. Thứ tự và thời lượng là gợi ý để nhà trường điều chỉnh theo kế hoạch giáo dục.",
  lessons,
  learningTopics:topics,
  practice:lessons.map(x=>makeNode(x,"practice")),
  review:lessons.map(x=>makeNode(x,"review")),
  assessment:lessons.map(x=>makeNode(x,"assessment"))
 };
})();