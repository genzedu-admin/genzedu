/* GenZ Edu · Toán lớp 1 · Học kì I
 * Học liệu theo chủ đề, bám yêu cầu cần đạt của Chương trình GDPT 2018.
 * Không phụ thuộc bộ SGK; giáo viên điều chỉnh thứ tự và thời lượng theo kế hoạch giáo dục.
 * Các hoạt động số lượng dùng hình ảnh/thao tác trực quan trước khi chuyển sang kí hiệu.
 */
(function(){
 const makeNode=(item,part)=>({title:item.title,desc:item.subtitle,content:item,initialPart:part||"lesson",children:[]});
 const lessons=[
  {
   id:"toan1-hk1-bai-01",title:"Bài 1. Làm quen với tập hợp",subtitle:"Quan sát, phân loại và nhận biết nhóm đồ vật",duration:"1–2 tiết gợi ý",
   goals:["Nhận biết một nhóm đồ vật, con vật hoặc hình ảnh theo dấu hiệu chung.","Biết phân loại đối tượng theo một đặc điểm dễ nhận thấy như màu sắc, hình dạng hoặc công dụng.","Diễn đạt được cách em chọn và xếp các đối tượng."],
   materials:["Thẻ hình đồ dùng học tập, con vật, trái cây và hình hình học.","Đồ vật thật an toàn trong lớp học; khay hoặc vòng để phân nhóm."],
   parts:{
    lesson:{label:"Bài học",sections:[
     {heading:"1. Quan sát và tìm điểm giống nhau",body:["Quan sát các đồ vật quanh em. Có đồ vật dùng để học tập, có đồ vật dùng để vui chơi, có đồ vật dùng trong gia đình.","Một nhóm là tập hợp những đối tượng được gom lại theo một dấu hiệu chung. Ví dụ: nhóm bút chì, nhóm quả, nhóm hình tròn.","Em hãy nói tên nhóm và nêu dấu hiệu giúp em nhận ra nhóm đó."]},
     {heading:"2. Phân loại theo một dấu hiệu",body:["Chọn các thẻ hình có cùng màu để xếp thành một nhóm.","Chọn các hình có cùng dạng: hình tròn, hình vuông hoặc hình tam giác.","Có thể phân loại cùng một bộ hình theo nhiều cách khác nhau. Khi đổi dấu hiệu, cách xếp nhóm cũng có thể thay đổi."]},
     {heading:"3. Em vận dụng",body:["Tìm trong cặp sách những đồ dùng có cùng công dụng.","Xếp đồ vật về đúng vị trí sau khi học. Không đưa vật nhỏ hoặc vật sắc nhọn vào trò chơi nếu chưa có người lớn hướng dẫn."]}
    ],teacherNotes:["Ưu tiên đồ vật thật và thao tác trực tiếp; không yêu cầu học sinh dùng thuật ngữ tập hợp ở mức trừu tượng.","Chấp nhận nhiều cách phân loại hợp lí nếu học sinh nêu rõ dấu hiệu."]},
    practice:{label:"Luyện tập",intro:"Quan sát từng nhóm hình và chọn cách phân loại phù hợp.",exercises:[
     {type:"choice",question:"Bút chì, thước kẻ và quyển vở phù hợp với nhóm nào?",options:["Đồ dùng học tập","Con vật","Trái cây"],answer:0,explanation:"Đây đều là những đồ dùng thường dùng khi học tập."},
     {type:"choice",question:"Nếu xếp hình theo màu sắc, em cần chú ý điều gì?",options:["Màu của hình","Tên người vẽ","Kích thước quyển vở"],answer:0,explanation:"Ta đang phân loại theo màu sắc nên cần quan sát màu của hình."},
     {type:"speak",question:"Em hãy kể tên một nhóm đồ vật ở nhà và nói điểm chung của nhóm.",sample:"Ví dụ: Nhóm thìa gồm những đồ vật dùng để xúc thức ăn.",explanation:"Em có thể chọn nhóm khác phù hợp với cuộc sống của mình."}
    ]},
    review:{label:"Ôn tập",summary:["Nhóm gồm những đối tượng được gom lại theo một dấu hiệu chung.","Có thể phân loại theo màu sắc, hình dạng hoặc công dụng.","Một bộ đồ vật có thể được phân loại theo nhiều cách."],activities:[
     {question:"Nêu một dấu hiệu để xếp các đồ vật thành nhóm.",expected:"Nêu được một dấu hiệu như cùng màu, cùng hình dạng hoặc cùng công dụng."},
     {question:"Hãy tự tạo một nhóm gồm ba đồ vật.",expected:"Chọn được ba đối tượng có một điểm chung và nói được điểm chung đó."}
    ],memory:"Quan sát – Tìm điểm chung – Xếp nhóm."},
    assessment:{label:"Kiểm tra",intro:"Đánh giá qua thao tác phân loại và lời giải thích ngắn.",tasks:[
     {name:"Nhận biết nhóm",prompt:"Chọn nhóm gồm các đồ dùng học tập.",criteria:"Chọn đúng các đồ dùng học tập.",points:1},
     {name:"Phân loại",prompt:"Xếp các hình theo màu hoặc hình dạng.",criteria:"Xếp nhất quán theo một dấu hiệu.",points:1},
     {name:"Giải thích",prompt:"Nói điểm chung của nhóm vừa xếp.",criteria:"Nêu được dấu hiệu phân loại.",points:1}
    ],rubric:[{range:"3 điểm",level:"Thực hiện vững",description:"Phân loại và giải thích rõ."},{range:"2 điểm",level:"Đang hình thành",description:"Phân loại được khi có gợi ý."},{range:"0–1 điểm",level:"Cần luyện thêm",description:"Cần thao tác với đồ vật thật và làm mẫu từng bước."}],feedback:"Ghi nhận cách suy nghĩ riêng của học sinh; khuyến khích em giải thích cách xếp."}
   }
  },
  {
   id:"toan1-hk1-bai-02",title:"Bài 2. Các số 0 và 1",subtitle:"Nhận biết số lượng không và một; đọc, viết số 0 và số 1",duration:"2 tiết gợi ý",
   goals:["Nhận biết số 0 biểu thị nhóm không có đối tượng và số 1 biểu thị nhóm có một đối tượng.","Đọc, viết được các số 0 và 1 theo mẫu.","Ghép được số với nhóm đồ vật tương ứng."],
   materials:["Thẻ số 0, 1; que tính, nắp chai lớn hoặc đồ vật an toàn.","Tranh nhóm có một và không có đối tượng."],
   parts:{
    lesson:{label:"Bài học",sections:[
     {heading:"1. Khám phá số 0",body:["Quan sát một chiếc đĩa không có quả nào. Ta nói trên đĩa có không quả.","Số 0 dùng để biểu thị số lượng không có đối tượng nào trong nhóm đang xét.","Đọc số: không. Quan sát và viết số 0 theo mẫu."]},
     {heading:"2. Khám phá số 1",body:["Đặt một que tính lên bàn. Ta nói có một que tính.","Số 1 biểu thị nhóm có đúng một đối tượng. Đọc số: một.","Quan sát dạng viết số 1 và tập viết theo mẫu."]},
     {heading:"3. Ghép số với số lượng",body:["Nhìn nhóm đồ vật, đếm số lượng rồi chọn thẻ số tương ứng.","Nếu nhóm không có đồ vật, chọn số 0. Nếu nhóm có một đồ vật, chọn số 1.","Đếm bằng cách chỉ vào từng đối tượng; không đếm một đối tượng nhiều lần."]}
    ],teacherNotes:["Dùng tình huống trực quan như chiếc đĩa trống và một đồ vật đơn lẻ để làm rõ ý nghĩa số 0, số 1.","Không đồng nhất số 0 với việc không nhìn thấy đồ vật nếu đồ vật chỉ bị che khuất."]},
    practice:{label:"Luyện tập",intro:"Đếm hình, chọn số rồi tập viết theo mẫu.",exercises:[
     {type:"choice",question:"Một chiếc đĩa không có quả táo. Số nào biểu thị số quả táo?",options:["0","1","2"],answer:0,explanation:"Không có quả táo nào nên số lượng là 0."},
     {type:"choice",question:"Trên bàn có một quyển sách. Chọn số thích hợp.",options:["0","1","3"],answer:1,explanation:"Có một quyển sách nên chọn số 1."},
     {type:"practice",question:"Em hãy viết số 0 và số 1 mỗi số ba lần theo mẫu.",sample:"Người lớn quan sát chiều cao và hướng viết theo mẫu.",explanation:"Viết chậm, đúng nét; không cần viết nhanh."}
    ]},
    review:{label:"Ôn tập",summary:["Số 0 biểu thị không có đối tượng nào trong nhóm.","Số 1 biểu thị có một đối tượng.","Cần đếm và chọn số phù hợp với số lượng."],activities:[
     {question:"Khi hộp không có viên bi nào, ta chọn số nào?",expected:"Số 0."},
     {question:"Khi có một bông hoa, ta chọn số nào?",expected:"Số 1."}
    ],memory:"Không có: 0 · Một đồ vật: 1."},
    assessment:{label:"Kiểm tra",intro:"Học sinh thực hiện nhận biết, ghép số và viết số.",tasks:[
     {name:"Hiểu số 0",prompt:"Chọn số biểu thị nhóm không có đồ vật.",criteria:"Chọn đúng số 0.",points:1},
     {name:"Hiểu số 1",prompt:"Chọn số biểu thị một đồ vật.",criteria:"Chọn đúng số 1.",points:1},
     {name:"Viết số",prompt:"Viết số 0 và số 1 theo mẫu.",criteria:"Nhận dạng và viết được hai số.",points:1}
    ],rubric:[{range:"3 điểm",level:"Thực hiện vững",description:"Nhận biết, ghép và viết đúng hai số."},{range:"2 điểm",level:"Đang hình thành",description:"Làm đúng phần lớn nhiệm vụ khi có nhắc."},{range:"0–1 điểm",level:"Cần luyện thêm",description:"Cần thao tác với nhóm đồ vật thật."}],feedback:"Cho học sinh thêm thời gian quan sát và đếm; không gây áp lực khi luyện viết."}
   }
  },
  {
   id:"toan1-hk1-bai-03",title:"Bài 3. Các số từ 2 đến 5",subtitle:"Đếm, đọc, viết và biểu diễn số lượng từ 2 đến 5",duration:"3–4 tiết gợi ý",
   goals:["Đếm được số lượng đồ vật từ 2 đến 5.","Đọc, viết các số 2, 3, 4, 5.","Biểu diễn một số lượng bằng đồ vật, hình vẽ hoặc chấm tròn.","Ghép đúng chữ số với nhóm có số lượng tương ứng."],
   materials:["Que tính, khối lập phương, thẻ chấm tròn và thẻ số 2–5.","Tranh nhóm đồ vật có số lượng từ 2 đến 5."],
   parts:{
    lesson:{label:"Bài học",sections:[
     {heading:"1. Đếm nhóm có hai và ba đối tượng",body:["Đặt hai que tính cạnh nhau. Chỉ lần lượt và đếm: một, hai. Nhóm có hai đối tượng được biểu thị bằng số 2.","Đặt ba khối lập phương. Chỉ từng khối và đếm: một, hai, ba. Nhóm có ba đối tượng được biểu thị bằng số 3.","Quan sát cách viết số 2 và số 3; đọc số và viết theo mẫu."]},
     {heading:"2. Đếm nhóm có bốn và năm đối tượng",body:["Xếp bốn đồ vật thành một hàng, chạm hoặc chỉ vào từng đồ vật khi đếm. Kết quả là bốn, viết số 4.","Xếp năm đồ vật và đếm lần lượt. Kết quả là năm, viết số 5.","Có thể xếp đồ vật thành hàng, vòng tròn hoặc cụm; cần đánh dấu cách đếm để không bỏ sót hoặc đếm lặp."]},
     {heading:"3. Biểu diễn số lượng",body:["Số 3 có thể được biểu diễn bằng ba que tính, ba chấm tròn hoặc ba hình vẽ.","Một số có thể biểu thị số lượng của nhiều loại đồ vật khác nhau.","Nhìn số, lấy đúng số đồ vật; nhìn đồ vật, chọn đúng số."]}
    ],teacherNotes:["Dạy đếm gắn với thao tác tương ứng một-một: mỗi đồ vật được đếm đúng một lần.","Dùng nhiều cách sắp xếp để học sinh hiểu số lượng không thay đổi khi vị trí đồ vật thay đổi."]},
    practice:{label:"Luyện tập",intro:"Em hãy đếm chậm, chỉ vào từng hình rồi chọn số.",exercises:[
     {type:"choice",question:"Có ba ngôi sao. Chọn số đúng.",options:["2","3","4"],answer:1,explanation:"Ba ngôi sao được biểu thị bằng số 3."},
     {type:"choice",question:"Số nào biểu thị năm đồ vật?",options:["3","4","5"],answer:2,explanation:"Số 5 biểu thị nhóm có năm đồ vật."},
     {type:"choice",question:"Số đứng ngay sau số 2 là số nào?",options:["1","3","5"],answer:1,explanation:"Đếm tiếp sau hai là ba."},
     {type:"practice",question:"Lấy bốn que tính, xếp thành một hàng và đếm.",sample:"Có đúng bốn que tính; mỗi que được đếm một lần.",explanation:"Em vừa thao tác vừa đọc số để không bỏ sót."}
    ]},
    review:{label:"Ôn tập",summary:["Đọc và viết được các số 2, 3, 4, 5.","Đếm từng đối tượng một lần.","Có thể biểu diễn số lượng bằng vật thật, hình vẽ hoặc chấm tròn."],activities:[
     {question:"Dùng chấm tròn biểu diễn số 4.",expected:"Vẽ hoặc chọn đúng bốn chấm tròn."},
     {question:"Lấy năm đồ vật và đếm.",expected:"Lấy đủ năm đối tượng và đếm đúng thứ tự."}
    ],memory:"Đếm từng vật – Đọc số – Viết số – Biểu diễn số lượng."},
    assessment:{label:"Kiểm tra",intro:"Có thể dùng đồ vật thật hoặc tranh ảnh để đánh giá.",tasks:[
     {name:"Đếm",prompt:"Đếm một nhóm có từ 2 đến 5 đồ vật.",criteria:"Đếm đúng, không bỏ sót hoặc lặp.",points:1},
     {name:"Nhận biết số",prompt:"Chọn chữ số tương ứng với nhóm hình.",criteria:"Ghép đúng số với số lượng.",points:1},
     {name:"Biểu diễn",prompt:"Dùng chấm tròn hoặc que tính biểu diễn số 4.",criteria:"Biểu diễn đủ bốn đối tượng.",points:1},
     {name:"Viết số",prompt:"Viết một số bất kì trong các số 2, 3, 4, 5 theo mẫu.",criteria:"Viết nhận dạng được số đã chọn.",points:1}
    ],rubric:[{range:"4 điểm",level:"Thực hiện vững",description:"Đếm, ghép và biểu diễn chính xác."},{range:"2–3 điểm",level:"Đang hình thành",description:"Hoàn thành phần lớn nhiệm vụ khi có gợi ý."},{range:"0–1 điểm",level:"Cần luyện thêm",description:"Cần tăng cường thao tác đếm bằng vật thật."}],feedback:"Khen cách đếm cẩn thận; cho phép học sinh dùng vật thật để tự kiểm tra."}
   }
  },
  {
   id:"toan1-hk1-bai-04",title:"Bài 4. Các số từ 6 đến 10",subtitle:"Đếm, đọc, viết và biểu diễn số lượng từ 6 đến 10",duration:"3–4 tiết gợi ý",
   goals:["Đếm được số lượng từ 6 đến 10 bằng thao tác một-một.","Đọc, viết các số 6, 7, 8, 9, 10.","Nhận biết số 10 gồm một chục đơn vị theo cách trực quan ban đầu.","Biểu diễn số lượng bằng đồ vật hoặc chấm tròn."],
   materials:["Que tính, bó que gồm 10 que; thẻ số 6–10.","Tranh nhóm đồ vật có số lượng từ 6 đến 10."],
   parts:{
    lesson:{label:"Bài học",sections:[
     {heading:"1. Đếm từ sáu đến tám",body:["Xếp sáu que tính và đếm lần lượt. Nhóm có sáu đối tượng được biểu thị bằng số 6.","Làm tương tự với bảy và tám đồ vật. Đọc, viết số 7 và số 8 theo mẫu.","Khi số lượng nhiều hơn, em có thể xếp thành hàng hoặc thành nhóm nhỏ để đếm dễ hơn."]},
     {heading:"2. Đếm chín và mười",body:["Đếm chín đồ vật và chọn số 9.","Đếm mười que tính. Số lượng mười được biểu thị bằng số 10; số 10 được viết bằng hai chữ số 1 và 0.","Có thể bó mười que tính thành một bó để nhận biết trực quan một nhóm mười đơn vị."]},
     {heading:"3. Đọc, viết và biểu diễn",body:["Đọc lần lượt các số 6, 7, 8, 9, 10.","Nhìn số và lấy đủ số lượng đồ vật tương ứng.","Nhìn nhóm đồ vật và chọn số phù hợp. Đổi cách xếp nhưng giữ nguyên số đồ vật thì số lượng vẫn không thay đổi."]}
    ],teacherNotes:["Không yêu cầu học sinh học thuộc khái niệm hàng chục ở mức trừu tượng; chỉ giới thiệu bó mười que như trực quan.","Đảm bảo hình minh họa có đúng số lượng; tránh dùng hình trang trí gây nhầm khi đếm."]},
    practice:{label:"Luyện tập",intro:"Đếm theo nhóm và chọn số phù hợp.",exercises:[
     {type:"choice",question:"Số nào đứng ngay sau số 6?",options:["5","7","9"],answer:1,explanation:"Sau số 6 là số 7."},
     {type:"choice",question:"Số nào biểu thị chín đồ vật?",options:["8","9","10"],answer:1,explanation:"Chín đồ vật được biểu thị bằng số 9."},
     {type:"choice",question:"Số 10 được viết bằng những chữ số nào?",options:["1 và 0","1 và 1","0 và 2"],answer:0,explanation:"Số 10 gồm chữ số 1 đứng trước và chữ số 0 đứng sau."},
     {type:"practice",question:"Lấy mười que tính, đếm rồi bó lại thành một bó.",sample:"Có đủ mười que tính trong một bó.",explanation:"Thao tác giúp em nhận biết nhóm mười một cách trực quan."}
    ]},
    review:{label:"Ôn tập",summary:["Đọc và viết được các số 6, 7, 8, 9, 10.","Đếm theo thứ tự, mỗi đồ vật một lần.","Số 10 viết bằng hai chữ số 1 và 0."],activities:[
     {question:"Đọc dãy số từ 6 đến 10.",expected:"Đọc đúng thứ tự 6, 7, 8, 9, 10."},
     {question:"Dùng que tính biểu diễn số 8.",expected:"Lấy đúng tám que tính."},
     {question:"Viết số 10.",expected:"Viết đúng hai chữ số 1 và 0 theo thứ tự."}
    ],memory:"6 – 7 – 8 – 9 – 10."},
    assessment:{label:"Kiểm tra",intro:"Đánh giá bằng đếm, đọc, viết và thao tác với que tính.",tasks:[
     {name:"Đếm",prompt:"Đếm nhóm có từ 6 đến 10 đồ vật.",criteria:"Đếm đúng số lượng.",points:1},
     {name:"Đọc số",prompt:"Đọc một số bất kì từ 6 đến 10.",criteria:"Đọc đúng số được yêu cầu.",points:1},
     {name:"Viết số",prompt:"Viết số 9 và số 10.",criteria:"Viết đúng dạng số.",points:1},
     {name:"Biểu diễn",prompt:"Lấy đúng bảy que tính.",criteria:"Lấy đủ bảy que, không thừa hoặc thiếu.",points:1}
    ],rubric:[{range:"4 điểm",level:"Thực hiện vững",description:"Đếm, đọc, viết và biểu diễn đúng."},{range:"2–3 điểm",level:"Đang hình thành",description:"Hoàn thành phần lớn nhiệm vụ khi có gợi ý."},{range:"0–1 điểm",level:"Cần luyện thêm",description:"Cần luyện đếm theo nhóm nhỏ và đối chiếu số."}],feedback:"Khuyến khích học sinh tự kiểm tra bằng cách đếm lại hoặc xếp thành hàng."}
   }
  },
  {
   id:"toan1-hk1-bai-05",title:"Bài 5. So sánh số lượng",subtitle:"Nhận biết nhiều hơn, ít hơn và bằng nhau",duration:"2–3 tiết gợi ý",
   goals:["So sánh được số lượng hai nhóm bằng cách ghép đôi từng đối tượng.","Sử dụng đúng các từ nhiều hơn, ít hơn, bằng nhau.","Giải thích được kết quả so sánh bằng thao tác trực quan."],
   materials:["Hai nhóm đồ vật nhỏ, thẻ hình và khay xếp đôi."],
   parts:{
    lesson:{label:"Bài học",sections:[
     {heading:"1. So sánh bằng cách ghép đôi",body:["Đặt ba chiếc cốc và hai chiếc thìa thành hai hàng. Ghép mỗi chiếc thìa với một chiếc cốc.","Có một chiếc cốc chưa được ghép đôi. Vậy số cốc nhiều hơn số thìa; số thìa ít hơn số cốc.","Ghép đôi giúp em so sánh mà không cần chỉ nhìn bằng mắt."]},
     {heading:"2. Nhận biết hai nhóm bằng nhau",body:["Đặt ba chiếc cốc và ba chiếc thìa. Ghép từng chiếc cốc với một chiếc thìa.","Không còn đồ vật nào thừa ở cả hai nhóm. Hai nhóm có số lượng bằng nhau.","Em có thể xếp các đồ vật thành hai hàng thẳng để dễ quan sát."]},
     {heading:"3. Diễn đạt kết quả",body:["Dùng các từ nhiều hơn, ít hơn, bằng nhau để nói kết quả.","Khi so sánh, cần so sánh số lượng chứ không chỉ so sánh kích thước đồ vật.","Thử đổi vị trí các đồ vật rồi ghép đôi lại để kiểm tra."]}
    ],teacherNotes:["Dùng ghép đôi một-một làm cơ sở; tránh chỉ dựa vào độ dài hàng vì khoảng cách giữa các vật có thể khác nhau.","Chấp nhận câu nói theo hai chiều: A nhiều hơn B và B ít hơn A."]},
    practice:{label:"Luyện tập",intro:"Quan sát hai nhóm và chọn từ diễn đạt phù hợp.",exercises:[
     {type:"choice",question:"Nhóm A có 4 quả bóng, nhóm B có 2 quả bóng. Nhóm nào nhiều hơn?",options:["Nhóm A","Nhóm B","Hai nhóm bằng nhau"],answer:0,explanation:"Bốn nhiều hơn hai nên nhóm A nhiều hơn."},
     {type:"choice",question:"Hai nhóm đều có 5 bông hoa. Ta nói gì?",options:["Nhóm thứ nhất nhiều hơn","Nhóm thứ hai ít hơn","Hai nhóm bằng nhau"],answer:2,explanation:"Hai nhóm đều có năm bông hoa nên số lượng bằng nhau."},
     {type:"speak",question:"Em hãy tự lấy hai nhóm đồ vật và nói nhóm nào nhiều hơn hoặc ít hơn.",sample:"Ví dụ: Nhóm bút có nhiều hơn nhóm tẩy.",explanation:"Em nên ghép đôi từng đồ vật để kiểm tra."}
    ]},
    review:{label:"Ôn tập",summary:["Ghép đôi từng đối tượng để so sánh số lượng.","Nhiều hơn, ít hơn và bằng nhau là các cách diễn đạt kết quả so sánh.","Kích thước hoặc cách xếp không quyết định số lượng."],activities:[
     {question:"Nêu cách kiểm tra hai nhóm có bằng nhau không.",expected:"Ghép đôi từng đối tượng và xem có vật nào thừa."},
     {question:"Tạo hai nhóm có số lượng không bằng nhau.",expected:"Tạo được hai nhóm và nói đúng nhóm nhiều hơn/ít hơn."}
    ],memory:"Ghép đôi – Quan sát phần thừa – Nói kết quả."},
    assessment:{label:"Kiểm tra",intro:"Cho học sinh thao tác với hai nhóm vật thật.",tasks:[
     {name:"Ghép đôi",prompt:"Ghép đôi hai nhóm đồ vật.",criteria:"Ghép đúng từng cặp.",points:1},
     {name:"So sánh",prompt:"Chỉ ra nhóm nhiều hơn hoặc ít hơn.",criteria:"Nêu đúng kết quả.",points:1},
     {name:"Bằng nhau",prompt:"Tạo hai nhóm có số lượng bằng nhau.",criteria:"Hai nhóm ghép đôi hết, không thừa.",points:1}
    ],rubric:[{range:"3 điểm",level:"Thực hiện vững",description:"So sánh và diễn đạt đúng."},{range:"2 điểm",level:"Đang hình thành",description:"Làm được khi có hướng dẫn."},{range:"0–1 điểm",level:"Cần luyện thêm",description:"Cần tăng cường thao tác ghép đôi."}],feedback:"Ưu tiên cho học sinh tự thao tác trước khi trả lời bằng lời."}
   }
  },
  {
   id:"toan1-hk1-bai-06",title:"Bài 6. Thứ tự các số từ 0 đến 10",subtitle:"Sắp xếp, tìm số liền trước và số liền sau",duration:"2 tiết gợi ý",
   goals:["Sắp xếp được các số từ 0 đến 10 theo thứ tự tăng dần.","Nhận biết số liền trước, số liền sau trong dãy số đã học.","Đọc được dãy số xuôi và ngược trong phạm vi phù hợp."],
   materials:["Thẻ số 0–10; đường số lớn trên sàn hoặc giấy.","Que tính và bảng số."],
   parts:{
    lesson:{label:"Bài học",sections:[
     {heading:"1. Xếp các số theo thứ tự",body:["Đặt các thẻ số 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 thành một hàng từ trái sang phải.","Đọc dãy số từ 0 đến 10. Mỗi số tiếp theo biểu thị số lượng lớn hơn số đứng ngay trước nó một đơn vị.","Đi theo đường số và đọc số tại mỗi bước."]},
     {heading:"2. Số liền trước và số liền sau",body:["Trong dãy 3, 4, 5, số 4 đứng ngay sau số 3 và ngay trước số 5.","Số đứng ngay sau một số được gọi là số liền sau; số đứng ngay trước được gọi là số liền trước.","Dùng thẻ số đặt cạnh nhau để tìm số liền trước hoặc liền sau."]},
     {heading:"3. Luyện đọc dãy số",body:["Đọc dãy số tăng dần từ 0 đến 10.","Đọc ngược từ 10 về 0 khi đã sẵn sàng.","Nếu quên, em có thể quan sát đường số và chỉ lần lượt từng số."]}
    ],teacherNotes:["Dùng đường số và vận động bước chân để hỗ trợ học sinh; tránh yêu cầu ghi nhớ máy móc khi chưa hiểu thứ tự.","Có thể giảm phạm vi dãy số khi học sinh cần thêm hỗ trợ."]},
    practice:{label:"Luyện tập",intro:"Chọn số còn thiếu hoặc số đứng cạnh số đã cho.",exercises:[
     {type:"choice",question:"Số nào đứng ngay sau số 4?",options:["3","5","7"],answer:1,explanation:"Trong dãy số, sau 4 là 5."},
     {type:"choice",question:"Số nào đứng ngay trước số 8?",options:["6","7","9"],answer:1,explanation:"Trong dãy số, trước 8 là 7."},
     {type:"choice",question:"Điền số còn thiếu: 6, 7, __, 9.",options:["5","8","10"],answer:1,explanation:"Số còn thiếu là 8."},
     {type:"speak",question:"Em hãy đọc dãy số từ 0 đến 10.",sample:"0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10.",explanation:"Đọc lần lượt, rõ ràng và có thể chỉ vào từng thẻ số."}
    ]},
    review:{label:"Ôn tập",summary:["Các số từ 0 đến 10 có thứ tự xác định.","Số liền sau đứng ngay sau một số trong dãy.","Số liền trước đứng ngay trước một số trong dãy."],activities:[
     {question:"Tìm số liền sau của 7.",expected:"Số 8."},
     {question:"Tìm số liền trước của 5.",expected:"Số 4."},
     {question:"Sắp xếp 2, 0, 1 theo thứ tự tăng dần.",expected:"0, 1, 2."}
    ],memory:"Nhìn dãy số – Tìm vị trí – Đọc số liền trước/sau."},
    assessment:{label:"Kiểm tra",intro:"Đánh giá qua sắp xếp thẻ số và trả lời câu hỏi.",tasks:[
     {name:"Sắp xếp",prompt:"Sắp xếp ba thẻ số theo thứ tự tăng dần.",criteria:"Xếp đúng thứ tự.",points:1},
     {name:"Số liền sau",prompt:"Nêu số liền sau của 6.",criteria:"Trả lời số 7.",points:1},
     {name:"Số liền trước",prompt:"Nêu số liền trước của 9.",criteria:"Trả lời số 8.",points:1}
    ],rubric:[{range:"3 điểm",level:"Thực hiện vững",description:"Sắp xếp và xác định số liền trước/sau chính xác."},{range:"2 điểm",level:"Đang hình thành",description:"Làm được với đường số hỗ trợ."},{range:"0–1 điểm",level:"Cần luyện thêm",description:"Cần thao tác trực tiếp với thẻ số."}],feedback:"Khuyến khích học sinh dùng đường số để tự tìm câu trả lời."}
   }
  },
  {
   id:"toan1-hk1-bai-07",title:"Bài 7. Hình vuông, hình tròn, hình tam giác và hình chữ nhật",subtitle:"Nhận biết hình phẳng qua đồ vật quen thuộc",duration:"2–3 tiết gợi ý",
   goals:["Nhận biết hình vuông, hình tròn, hình tam giác và hình chữ nhật.","Gọi tên được hình qua tranh hoặc đồ vật quen thuộc.","Tìm và ghép được các hình để tạo hình ảnh đơn giản."],
   materials:["Bộ hình phẳng bằng bìa; đồ vật quen thuộc có dạng hình học.","Tranh ghép hình và giấy vẽ."],
   parts:{
    lesson:{label:"Bài học",sections:[
     {heading:"1. Nhận biết hình tròn và hình tam giác",body:["Quan sát hình tròn: đường bao cong khép kín, không có góc.","Quan sát hình tam giác: có ba cạnh và ba đỉnh.","Tìm đồ vật quen thuộc có dạng gần giống hình tròn hoặc hình tam giác."]},
     {heading:"2. Nhận biết hình vuông và hình chữ nhật",body:["Hình vuông có bốn cạnh bằng nhau và bốn góc vuông.","Hình chữ nhật có bốn góc vuông; hai cặp cạnh đối diện bằng nhau.","Quan sát các mặt đồ vật để tìm hình vuông hoặc hình chữ nhật."]},
     {heading:"3. Ghép hình sáng tạo",body:["Dùng các hình phẳng để ghép thành ngôi nhà, con thuyền hoặc robot.","Nói tên những hình em đã sử dụng.","Một hình ảnh có thể được tạo từ nhiều hình phẳng khác nhau."]}
    ],teacherNotes:["Cho học sinh cầm, xoay và sờ đường biên các hình; không chỉ nhận diện theo màu sắc.","Tránh khẳng định mọi vật có hình dạng gần giống đều là hình hình học chính xác."]},
    practice:{label:"Luyện tập",intro:"Quan sát hình và chọn tên đúng.",exercises:[
     {type:"choice",question:"Hình có ba cạnh là hình gì?",options:["Hình tròn","Hình tam giác","Hình chữ nhật"],answer:1,explanation:"Hình tam giác có ba cạnh."},
     {type:"choice",question:"Hình nào không có góc?",options:["Hình tròn","Hình vuông","Hình tam giác"],answer:0,explanation:"Hình tròn không có góc."},
     {type:"choice",question:"Hình có bốn góc vuông và bốn cạnh bằng nhau là hình gì?",options:["Hình vuông","Hình tròn","Hình tam giác"],answer:0,explanation:"Đó là hình vuông."},
     {type:"practice",question:"Dùng các hình phẳng để ghép một ngôi nhà rồi gọi tên các hình đã dùng.",sample:"Có thể dùng hình tam giác làm mái và hình vuông hoặc chữ nhật làm thân nhà.",explanation:"Có nhiều cách ghép đúng và sáng tạo."}
    ]},
    review:{label:"Ôn tập",summary:["Nhận biết hình tròn, hình tam giác, hình vuông và hình chữ nhật.","Hình tam giác có ba cạnh; hình tròn không có góc.","Có thể dùng hình phẳng để ghép thành hình ảnh mới."],activities:[
     {question:"Kể tên bốn hình phẳng đã học.",expected:"Hình tròn, hình tam giác, hình vuông, hình chữ nhật."},
     {question:"Tìm một đồ vật có dạng gần giống hình chữ nhật.",expected:"Ví dụ: quyển sách, mặt bảng hoặc cánh cửa."}
    ],memory:"Nhìn đường bao – Đếm cạnh/góc – Gọi tên hình."},
    assessment:{label:"Kiểm tra",intro:"Đánh giá qua nhận diện, gọi tên và ghép hình.",tasks:[
     {name:"Nhận diện",prompt:"Chọn đúng hình tam giác trong bộ hình.",criteria:"Chọn đúng hình tam giác.",points:1},
     {name:"Gọi tên",prompt:"Gọi tên hai hình phẳng bất kì.",criteria:"Gọi đúng tên hai hình.",points:1},
     {name:"Vận dụng",prompt:"Ghép một hình ảnh từ ít nhất hai hình phẳng.",criteria:"Tạo được hình và nói tên các hình đã dùng.",points:1}
    ],rubric:[{range:"3 điểm",level:"Thực hiện vững",description:"Nhận diện và vận dụng linh hoạt."},{range:"2 điểm",level:"Đang hình thành",description:"Nhận diện được khi có gợi ý."},{range:"0–1 điểm",level:"Cần luyện thêm",description:"Cần thao tác với bộ hình trực quan."}],feedback:"Ghi nhận sự sáng tạo; không bắt buộc mọi học sinh ghép hình giống nhau."}
   }
  }
 ];
 const groups=[
  {title:"Làm quen với Toán học và các số",subtitle:"Quan sát, đếm và biểu diễn số lượng",ids:["toan1-hk1-bai-01","toan1-hk1-bai-02","toan1-hk1-bai-03","toan1-hk1-bai-04"]},
  {title:"So sánh và sắp xếp số",subtitle:"So sánh số lượng và nhận biết thứ tự",ids:["toan1-hk1-bai-05","toan1-hk1-bai-06"]},
  {title:"Hình học trực quan",subtitle:"Nhận biết và vận dụng các hình phẳng",ids:["toan1-hk1-bai-07"]}
 ];
 const find=id=>lessons.find(x=>x.id===id);
 window.GENZEDU_TOAN1_HK1={
  subject:"Toán",grade:1,semester:"Học kì I",
  note:"Học liệu theo chủ đề, bám yêu cầu cần đạt của Chương trình GDPT 2018; thứ tự và thời lượng cần được giáo viên điều chỉnh theo kế hoạch giáo dục của nhà trường. Đây là đợt nội dung nền tảng đầu tiên, sẽ tiếp tục được mở rộng và rà soát.",
  lessons,
  learningTopics:groups.map(g=>({title:g.title,desc:g.subtitle,children:g.ids.map(id=>makeNode(find(id),"lesson"))})),
  practice:lessons.map(x=>makeNode(x,"practice")),
  review:lessons.map(x=>makeNode(x,"review")),
  assessment:lessons.map(x=>makeNode(x,"assessment"))
 };
})();