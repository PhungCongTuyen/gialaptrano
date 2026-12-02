# -*- coding: utf-8 -*-
"""Sinh data/cu_dan.json: danh sách cư dân khu phố (tên, nghề, lịch, câu thoại). Chạy: python3 tools/tao_cu_dan.py"""
import json, os
OUT_JSON = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "data", "cu_dan.json")
C = []
def r(id, ten, gioi, tuoi, nghe, model, ao, quan, toc_do, hay_den, lich, gioi_thieu, thoai, sang=(), toi=(), fan="", nguy_hiem=""):
    C.append(dict(id=id, ten=ten, gioi=gioi, tuoi=tuoi, nghe=nghe, model=model, ao=ao, quan=quan, toc_do=toc_do,
                  hay_den=list(hay_den), lich=lich, gioi_thieu=gioi_thieu, thoai=list(thoai), sang=list(sang), toi=list(toi),
                  fan=fan, nguy_hiem=nguy_hiem))

# ------------------------------------------------------------------ NAM
r("huy", "Em Huy", "nam", "tre", "sinh viên CNTT", "pho_nam_5", [0.95, 0.95, 0.93], [0.18, 0.24, 0.42], 1.35, ["shop", "food"],
  [[7, 8, "di"], [11, 13, "di"], [16, 18, "di"], [19, 22, "tan_gau", "tra_da"]],
  "Em chào anh! Em là Huy, sinh viên năm ba ngành công nghệ thông tin, em thuê trọ dãy cuối ngõ ạ.",
  ["Đồ án tốt nghiệp của em là làm chatbot. Làm xong mới thấy hơi sợ, nó code còn nhanh hơn em.",
   "Tháng này em toàn ăn mì tôm, tiền gửi về em dồn hết mua cái card màn hình cũ rồi.",
   "Thầy em bảo sau này ai biết dùng AI thì không mất việc. Em nghe xong vẫn thấy lo lo.",
   "Anh có biết chỗ nào sửa laptop rẻ không? Máy em sập nguồn hai lần trong tuần rồi.",
   "Bọn bạn em đứa nào cũng muốn làm streamer, mà làm thật mới biết khó, ngồi nói một mình cả tối.",
   "Mẹ em ở quê cứ gọi hỏi bao giờ ra trường đi làm. Em chưa dám nói là ngành em đang khó xin việc.",
   "Tiệm linh kiện đầu phố bán RAM cũ giá được lắm, anh có lên đời máy thì ra đó xem.",
   "Em đang tập chạy bộ buổi sáng, được ba hôm thì bỏ, hehe."],
  sang=["Em đang chạy ra trường, sáng nay thi giữa kỳ mà em mới ôn được nửa."],
  toi=["Tối nào em cũng ra quán trà đá ngồi tí cho đỡ chán, ở trọ một mình buồn lắm anh."],
  fan="Ơ anh là streamer em xem tối qua đúng không! Em còn donate mười nghìn đấy, anh có đọc tên em không?",
  nguy_hiem="Anh ơi, chiều nay em thấy hai người lạ cứ đứng nhìn vào nhà anh, em thấy không ổn đâu.")

r("hung", "Anh Hùng", "nam", "trung", "xe ôm", "pho_nam_2", [0.3, 0.45, 0.32], [0.22, 0.2, 0.18], 1.15, ["food", "tra_da"],
  [[7, 11, "tan_gau", "tra_da"], [11, 14, "di"], [14, 18, "tan_gau", "tra_da"], [18, 21, "di"]],
  "Anh Hùng xe ôm đầu ngõ đây. Đi đâu cứ gọi anh, quen biết anh lấy rẻ.",
  ["Trước một ngày anh chở cả chục cuốc, giờ ai cũng đặt xe trên ứng dụng, cả buổi được hai cuốc.",
   "Vợ anh bảo bỏ nghề đi làm bảo vệ, mà ngồi một chỗ anh chịu không nổi.",
   "Nghe đâu sắp có xe tự lái chở khách, đến lúc đó thì anh về quê trồng rau thôi.",
   "Chú mày có cần đi đâu xa thì bảo anh, đừng đi bộ ban đêm, đường ngang dưới kia không yên.",
   "Hôm qua chở một ông khách say, ông ấy kể bị công ty cho nghỉ vì máy móc. Thời buổi gì không biết.",
   "Con anh năm nay vào lớp một, tiền trường đóng một cục, anh chạy mãi chưa đủ.",
   "Uống cốc trà đá với anh không? Chú Bảy pha trà đậm, uống xong tỉnh cả người."],
  sang=["Sáng nay ế quá, ngồi từ sáu giờ đến giờ chưa ai đi."],
  toi=["Tối anh chạy thêm vài cuốc ở bến xe, đêm khách trả cao hơn."],
  fan="Thằng cháu anh bảo chú mày stream game nổi lắm hả? Giỏi, kiếm được tiền là quý.",
  nguy_hiem="Chú mày dính nợ ai à? Có mấy thằng xăm trổ hỏi anh nhà chú mày ở đâu, anh bảo không biết.")

r("tam", "Bác Tâm", "nam", "gia", "giáo viên về hưu", "pho_nam_4", [0.85, 0.82, 0.74], [0.3, 0.3, 0.32], 0.85, ["tra_da", "food"],
  [[6, 9, "di"], [9, 11, "tan_gau", "tra_da"], [15, 18, "tan_gau", "tra_da"], [18, 20, "di"]],
  "Bác là Tâm, dạy văn ba mươi năm, giờ về hưu ngồi đánh cờ với mấy ông trong xóm cho vui.",
  ["Hồi bác đi dạy, học trò phải chép bài bằng tay. Giờ bọn trẻ hỏi máy là có bài văn.",
   "Mất việc thì buồn, nhưng cháu còn trẻ, còn sức. Cái nghề nó bỏ mình chứ mình đừng bỏ mình.",
   "Sáng nào bác cũng đọc báo giấy, đọc trên điện thoại mỏi mắt lắm.",
   "Ván cờ hôm qua bác thua ông Lực, ông ấy đi nước xe hay quá.",
   "Nợ nần thì đừng giấu vợ. Vợ chồng cùng gánh thì nhẹ một nửa.",
   "Ngày xưa khu này toàn ruộng, bác còn nhớ cái ao đằng sau công trường kia.",
   "Cháu có rảnh thì sang nhà bác, bác cho mượn mấy cuốn sách, đọc cho đầu óc thư thả."],
  sang=["Bác đi bộ một vòng khu phố, già rồi phải vận động không thì cứng hết khớp."],
  fan="Cháu gái bác bảo cháu nói chuyện trên mạng có duyên. Cố lên, nhưng nhớ giữ lời ăn tiếng nói.",
  nguy_hiem="Cháu ạ, có mấy người lạ hỏi thăm cháu. Có chuyện gì thì báo công an phường, đừng tự xử.")

r("tuan", "Anh Tuấn", "nam", "trung", "thợ sửa xe máy", "pho_nam_9", [0.2, 0.28, 0.4], [0.15, 0.15, 0.17], 1.05, ["shop", "food"],
  [[7, 12, "di"], [13, 18, "di"], [18, 21, "tan_gau", "tra_da"]],
  "Tuấn, sửa xe ở góc ngã tư. Xe hỏng gì cứ dắt qua, anh xem cho.",
  ["Nghề sửa xe thì máy chưa thay được đâu, tay dính dầu nhớt cả ngày ấy mà.",
   "Bây giờ xe điện nhiều, anh đang phải học thêm sửa xe điện, già rồi học khó vào.",
   "Hôm qua có thằng mang xe đến, xăng thì không có, nó bảo xe hỏng. Anh cười suốt.",
   "Bà xã anh bán hàng ăn ở chợ, sáng nào cũng dậy từ bốn giờ, vất vả lắm.",
   "Chú có cái xe đạp cũ không dùng thì bán đồng nát cho chú Tư, được ít tiền cũng hay.",
   "Dạo này phụ tùng tăng giá, thay cái lốp mà khách cứ tưởng anh chặt chém.",
   "Thất nghiệp thì qua phụ anh mấy hôm cũng được, có cơm có tiền, đừng ngại."],
  toi=["Đóng cửa tiệm rồi, ra làm cốc trà đá với anh em cho thư giãn."],
  fan="Ê, cái clip chú livestream chơi game cả xóm truyền tay nhau xem đấy. Nổi rồi nhé!",
  nguy_hiem="Có đứa dắt xe qua tiệm anh hỏi chú mày ở đâu, mặt mũi bặm trợn lắm. Cẩn thận đấy.")

r("bay", "Chú Bảy", "nam", "gia", "bán trà đá", "pho_nam_7", [0.72, 0.6, 0.42], [0.25, 0.22, 0.2], 0.8, ["tra_da"],
  [[7, 22, "ban", "tra_da"]],
  "Chú Bảy bán trà đá ở góc này hai mươi năm rồi. Ngồi xuống làm cốc, chú mời.",
  ["Ngồi bán trà đá thì chuyện gì trong xóm chú cũng biết hết, khỏi cần đọc báo.",
   "Trà đá ba nghìn một cốc, mười năm nay chú không tăng giá đấy.",
   "Thằng Hùng xe ôm ngày nào cũng ngồi đây than ế khách, chú nghe mãi thuộc lòng.",
   "Bà nhà chú mất rồi, con cái đi làm xa, ra đây bán có người nói chuyện cho đỡ buồn.",
   "Cháu đừng nghĩ nhiều quá, cái gì cũng có cách. Uống cốc trà đi cho mát.",
   "Ngày xưa chú cũng làm công nhân nhà máy, nhà máy đóng cửa chú mới ra bán trà, cũng sống được.",
   "Hướng dương rang hôm nay giòn lắm, cắn thử một nắm đi."],
  sang=["Sáng chú phải đun nước pha trà từ sớm, mấy ông xe ôm ra là có ngay."],
  toi=["Tối đông khách nhất, mấy đứa sinh viên ra ngồi đến khuya."],
  fan="Mấy đứa sinh viên ngồi đây cứ mở điện thoại xem cháu stream, cười rần rần.",
  nguy_hiem="Cháu ơi, mấy thằng ngồi đây hôm qua nói chuyện nhà cháu, chú nghe giọng không lành đâu.")

r("dung", "Anh Dũng", "nam", "tre", "shipper", "pho_nam_1", [0.9, 0.5, 0.1], [0.12, 0.14, 0.2], 1.75, ["food", "jewelry_shop", "shop"],
  [[8, 12, "di"], [13, 20, "di"]],
  "Em là Dũng, shipper, ngày chạy cả trăm cây số. Anh cần giao gì cứ gọi em.",
  ["Nắng thế này mà khách cứ hủy đơn, chạy đến nơi thì không nghe máy, bực lắm.",
   "Nghe bảo sắp có máy bay không người lái giao hàng, đến lúc đấy thì anh em shipper nghỉ hết.",
   "Vợ em sắp sinh rồi, em phải chạy thêm đơn đêm cho có tiền sữa.",
   "Ứng dụng nó tính điểm từng phút, chậm một tí là bị trừ, áp lực hơn đi làm văn phòng anh ạ.",
   "Quán cơm đầu ngõ đơn nhiều nhất, chị Hằng nấu ngon nên khách đặt suốt.",
   "Đi giao hàng nhiều mới biết, thành phố này đường nào cũng tắc.",
   "Thôi em đi đây, còn ba đơn trễ giờ rồi!"],
  fan="Em xem anh stream lúc nghỉ trưa đấy, đang chờ đơn mà cười sặc cả nước.",
  nguy_hiem="Chiều nay em giao hàng ngang qua, thấy có thằng đứng rình trước cửa nhà anh mãi.")

r("nam", "Bà Năm", "nu", "gia", "chủ nhà trọ", "chu_tro", [0.8, 0.46, 0.5], [0.06, 0.06, 0.07], 0.7, ["jewelry_shop", "food"],
  [[6, 10, "ban", "nha_chu_tro"], [10, 11, "di"], [15, 19, "ban", "nha_chu_tro"], [19, 21, "ban", "nha_chu_tro"]],
  "Bà là Năm, chủ dãy trọ cháu đang ở đấy. Nhà bà ngay bên cạnh, cái nhà vàng có ban công cửa chớp xanh. Rảnh thì vào bà pha ấm trà.",
  ["Tiền nhà bà thu đúng mùng năm. Chậm vài hôm bà thông cảm, chứ chậm cả tháng là bà khó xử lắm.",
   "Bà cho thuê trọ ba mươi năm rồi, chưa năm nào thấy người ở trọ khó khăn như năm nay.",
   "Điện nước lên giá, bà cũng phải tăng tiền phòng chút ít, cháu đừng trách bà nhé.",
   "Ông nhà bà mất đã mười năm, con cái đi nước ngoài hết, bà ở một mình với dãy trọ này.",
   "Cái nhà bà xây từ thời bao cấp đấy, cửa chớp gỗ lim, ban công con tiện, giờ chẳng ai làm thế nữa.",
   "Vợ cháu chăm lắm, sáng nào cũng thấy dậy sớm quét sân. Đàn ông phải thương vợ vào.",
   "Đừng câu điện trong phòng nhé, chập cháy ra thì khổ cả dãy.",
   "Tối nào bà cũng xem phim bộ, tám giờ là bà đóng cửa đi ngủ rồi, già rồi không thức được.",
   "Cái tivi này con trai bà mua từ hồi nó chưa sang Đức, xem vẫn nét chán."],
  sang=["Sáng ra bà pha ấm trà ngồi xem thời sự, cháu có muốn vào làm chén không?"],
  toi=["Sắp tám giờ rồi, bà xem nốt tập phim rồi đóng cửa. Khóa cổng cẩn thận cho bà nhé."],
  fan="Nghe bảo cháu kiếm tiền bằng cái trò chơi trên mạng à? Thế thì tiền nhà đóng sớm cho bà nhé, hà hà.",
  nguy_hiem="Có mấy người lạ hỏi bà cháu ở phòng nào. Bà không nói. Nhưng cháu dính nợ nần thì giải quyết đi, đừng để lụy cả dãy trọ.")

r("khoa", "Anh Khoa", "nam", "tre", "lập trình viên mới nghỉ việc", "pho_nam_8", [0.62, 0.72, 0.85], [0.2, 0.2, 0.24], 1.2, ["shop", "food", "casino"],
  [[9, 12, "di"], [14, 17, "di"], [19, 22, "tan_gau", "tra_da"]],
  "Khoa, dân code. À, cựu dân code, công ty vừa cắt giảm cả phòng tôi tháng trước.",
  ["Nghe nói ông cũng bị cho nghỉ vì AI à? Phòng tôi mười hai người, giữ lại ba.",
   "Tôi gửi năm chục cái CV rồi, được hai cái hẹn phỏng vấn, đều hỏi biết dùng AI không.",
   "Vợ tôi bảo tạm thời chạy xe công nghệ, mà xe công nghệ cũng sắp tự lái rồi.",
   "Có hôm tôi ngồi xem ông stream, thấy cũng hay. Hay tôi cũng thử nhỉ?",
   "Tiền trợ cấp thôi việc chỉ đủ ba tháng. Tháng thứ tư thì không dám nghĩ.",
   "Tôi đang học thêm làm dữ liệu cho AI. Đời trớ trêu, dạy cái máy đã thay mình.",
   "Khi nào có việc gì làm chung được thì rủ tôi, hai thằng thất nghiệp còn hơn một."],
  fan="Ông nổi thật rồi đấy, kênh tăng follow nhanh hơn tôi tưởng. Cho tôi xin bí quyết với.",
  nguy_hiem="Ông vay nợ ngoài à? Cẩn thận, mấy chỗ đó lãi cắt cổ, đòi nợ thì không từ thủ đoạn gì đâu.")

r("phat", "Anh Phát", "nam", "trung", "buôn điện thoại cũ", "pho_nam_6", [0.15, 0.15, 0.16], [0.35, 0.3, 0.25], 1.1, ["jewelry_shop", "shop", "casino"],
  [[9, 13, "di"], [14, 19, "di"], [19, 23, "di"]],
  "Phát đây, chuyên điện thoại cũ, máy tính cũ. Cần bán cần mua gì cứ tìm anh.",
  ["Thời buổi này đồ cũ bán chạy hơn đồ mới, ai cũng thắt lưng buộc bụng.",
   "Máy cũ của chú bán đi thì được tầm vài trăm thôi, đừng kỳ vọng.",
   "Anh nghe nói câu lạc bộ bi-a cuối phố có mấy tay chơi lớn, chú đừng dây vào.",
   "Mua bán thì phải tỉnh. Hôm trước có đứa mang máy ăn trộm đến bán, anh gọi công an luôn.",
   "Bà xã anh cứ bảo anh đi đâu cũng cầm ba cái điện thoại, nghề nó thế.",
   "Nghe nói làm stream cần mic xịn với đèn. Có hàng cũ đẹp anh để giá tốt cho."],
  toi=["Tối anh qua bên quán bi-a chơi vài cơ, xả stress."],
  fan="Chú stream lên tay rồi đấy, lúc nào nâng cấp máy thì qua anh, hàng cũ mà ngon.",
  nguy_hiem="Bọn cho vay ở tiệm cầm đồ cuối phố đang nhắc tên chú. Anh nói thật, tránh xa tụi nó ra.")

r("sang", "Chú Sáng", "nam", "trung", "bảo vệ ca đêm", "pho_nam_2", [0.25, 0.32, 0.25], [0.18, 0.2, 0.22], 0.95, ["food", "tra_da"],
  [[14, 17, "di"], [17, 19, "tan_gau", "tra_da"], [21, 23, "di"]],
  "Sáng, bảo vệ ca đêm ở chung cư bên kia đường. Ngày ngủ đêm thức, tên Sáng mà toàn sống ban đêm.",
  ["Làm ca đêm lâu rồi, ban ngày ngủ không sâu, người cứ lờ đờ.",
   "Chung cư bên kia lắp camera nhận diện mặt rồi, nghe bảo sang năm cắt bớt bảo vệ.",
   "Khuya đường ngang dưới kia hay có đứa trấn lột, sau mười một giờ cháu đừng đi một mình.",
   "Vợ chú làm công nhân ca ngày, hai vợ chồng gặp nhau đúng bữa cơm tối.",
   "Thức đêm nhiều phải ăn uống đủ, không là sụt cân như chú đây này.",
   "Cháu stream khuya thì nhớ khóa cửa cẩn thận, dạo này trộm nhiều lắm."],
  toi=["Chú chuẩn bị vào ca, đêm nay lại thức trắng."],
  fan="Mấy đêm trực buồn chú mở cháu stream nghe cho vui, cháu nói chuyện lắm trò thật.",
  nguy_hiem="Đêm qua chú thấy có xe máy dừng trước cửa nhà cháu khá lâu, hai đứa đội mũ trùm. Cẩn thận nhé.")

r("minh", "Em Minh", "nam", "tre", "thợ phụ hồ", "pho_nam_3", [0.55, 0.55, 0.5], [0.3, 0.32, 0.36], 1.25, ["food", "tra_da"],
  [[6, 7, "di"], [11, 13, "tan_gau", "tra_da"], [17, 20, "di"]],
  "Em là Minh, phụ hồ ở công trình bên khu mới. Em ở quê lên được nửa năm.",
  ["Lương ngày của em ba trăm, nắng thì trên công trình như cái chảo rang.",
   "Công trường bỏ hoang trong ngõ bỏ lâu rồi, em nghe bảo chủ đầu tư bỏ trốn.",
   "Em định gom tiền học lái xe, có bằng thì làm tài xế đỡ cực hơn.",
   "Mẹ em hay gọi lên hỏi ăn uống thế nào, em toàn bảo ăn ngon cho mẹ yên tâm.",
   "Trưa nào em cũng ra đây ngồi uống trà đá, chỗ này mát nhất xóm.",
   "Anh có việc gì bốc vác, khuân đồ cứ gọi em, lấy rẻ thôi."],
  fan="Anh ơi em xem anh chơi game trên điện thoại lúc nghỉ trưa, anh chơi hay thật đấy!",
  nguy_hiem="Anh ơi hôm qua em thấy mấy người lạ hỏi đường đến nhà anh, em không chỉ đâu.")

r("long", "Anh Long", "nam", "tre", "nhân viên tín dụng", "pho_nam_8", [0.92, 0.94, 0.98], [0.1, 0.12, 0.2], 1.3, ["jewelry_shop", "food"],
  [[8, 9, "di"], [12, 13, "di"], [17, 20, "di"]],
  "Long, nhân viên tín dụng ngân hàng. Anh có nhu cầu vay vốn, mở thẻ thì cứ hỏi em nhé.",
  ["Chỉ tiêu tháng này của em còn thiếu mười hồ sơ vay, anh có quen ai cần vay không?",
   "Vay ngân hàng thì lãi thấp hơn vay ngoài nhiều, nhưng phải có thu nhập chứng minh.",
   "Ngân hàng em cũng đang dùng AI chấm điểm tín dụng, em nghĩ sắp đến lượt em rồi.",
   "Đừng bao giờ vay tín dụng đen nhé anh, em thấy nhiều người mất cả nhà vì nó rồi.",
   "Người yêu em giục cưới mà lương em còn phải trả góp cái xe.",
   "Mặc sơ mi đóng thùng giữa trời nắng này đúng là cực hình."],
  fan="Anh có thu nhập từ livestream ổn định chưa? Có sao kê sáu tháng là em làm hồ sơ vay được đấy, hehe.",
  nguy_hiem="Anh đang nợ bên ngoài phải không? Nếu cần, em tư vấn gộp nợ, đừng để bọn đòi nợ thuê làm khó.")

r("thanh", "Chú Thành", "nam", "trung", "thợ điện nước", "pho_nam_6", [0.35, 0.42, 0.55], [0.28, 0.25, 0.2], 1.0, ["shop", "food"],
  [[7, 11, "di"], [13, 17, "di"], [17, 19, "tan_gau", "tra_da"]],
  "Thành, điện nước. Nhà cháu bóng đèn hỏng hay ống nước rò thì gọi chú.",
  ["Mấy phòng trọ ở dãy ông Năm điện câu chằng chịt, chú sửa mãi không hết.",
   "Cháu stream cả đêm thì cẩn thận cái ổ cắm, cắm nhiều đồ quá dễ chập.",
   "Thằng con chú đang học trường nghề điện, nghề này còn cần người dài dài.",
   "Hôm nay chú leo lên mái sửa bồn nước, nắng hoa cả mắt.",
   "Vợ chú dặn đi làm về mua mớ rau, chú quên mất, về lại bị mắng.",
   "Đồ điện cũ đừng vứt, bán cho chú Tư ve chai, ông ấy trả giá được."],
  fan="Hôm qua thằng con chú cứ mở cháu stream ầm cả nhà. Thôi thì cháu kiếm được tiền là tốt.",
  nguy_hiem="Có đứa hỏi chú cháu đi làm về mấy giờ. Chú thấy lạ, cháu để ý đấy.")

r("quang", "Anh Quang", "nam", "tre", "huấn luyện viên gym", "pho_nam_10", [0.1, 0.1, 0.12], [0.1, 0.1, 0.12], 1.5, ["food"],
  [[6, 8, "di"], [10, 12, "di"], [16, 19, "di"]],
  "Quang, huấn luyện viên phòng tập ngã tư. Trông anh hơi gầy đấy, qua tập với em đi.",
  ["Ngồi máy tính nhiều thì phải vận động, không là đau lưng mỏi gối sớm lắm.",
   "Sáng em chạy năm cây quanh khu phố rồi mới mở phòng tập.",
   "Nghe bảo giờ có cả ứng dụng AI làm huấn luyện viên, nhưng nó có đỡ tạ cho anh được đâu.",
   "Ăn uống thất thường thì tập cũng không lên cơ, ăn đủ bữa vào anh.",
   "Phòng tập em đang giảm giá cho người trong xóm, tháng đầu miễn phí.",
   "Bạn gái em bảo em nói chuyện câu nào cũng lôi chuyện tập vào, hehe."],
  sang=["Chạy bộ buổi sáng là liều thuốc tốt nhất, mai anh dậy chạy cùng em không?"],
  fan="Anh stream thì thêm mục tập thể dục giữa giờ đi, em làm khách mời cho!",
  nguy_hiem="Mấy thằng lạ mặt hỏi về anh ở phòng tập em. Có gì gọi em, em có mấy thằng em to con.")

r("luc", "Ông Lực", "nam", "gia", "cựu chiến binh", "pho_nam_4", [0.4, 0.45, 0.3], [0.32, 0.35, 0.25], 0.8, ["tra_da"],
  [[6, 9, "di"], [9, 11, "tan_gau", "tra_da"], [15, 18, "tan_gau", "tra_da"]],
  "Ông là Lực, bộ đội về hưu, giờ làm trưởng ban an ninh khu phố.",
  ["Thanh niên phải đứng thẳng lưng lên. Khó khăn thì xắn tay áo mà làm.",
   "Ván cờ hôm qua ông thắng ông Tâm, ông ấy cứ đòi đánh lại.",
   "Khu phố mình dạo này hay mất trộm xe đạp, cháu để xe trong nhà nhé.",
   "Hồi ông còn ở đơn vị, nửa đêm báo động là dậy ngay. Giờ già rồi ngủ cũng không sâu.",
   "Vợ ông dặn kiêng rượu, mà gặp đồng đội cũ thì khó lắm.",
   "Cháu có gì oan ức, bị ai bắt nạt thì báo ông, ông đưa lên phường."],
  fan="Mấy đứa cháu ông bảo cháu nổi tiếng trên mạng. Nổi tiếng thì phải làm gương đấy nhé.",
  nguy_hiem="Ông nghe tin có bọn đòi nợ thuê lảng vảng quanh nhà cháu. Có chuyện là ông báo công an ngay.")

# ------------------------------------------------------------------ NỮ
r("lan", "Chị Lan", "nu", "trung", "bán xôi sáng", "pho_nu_2", [0.92, 0.85, 0.68], [0.3, 0.3, 0.35], 0.95, ["food"],
  [[6, 10, "ban", "food"], [15, 17, "di"]],
  "Chị Lan bán xôi đầu ngõ đây. Xôi xéo, xôi lạc, xôi gà, em ăn gì chị gói cho.",
  ["Ba giờ sáng chị đã dậy đồ xôi, bán đến chín mười giờ là hết.",
   "Chồng chị đi xuất khẩu lao động ba năm rồi, một mình chị nuôi hai đứa nhỏ.",
   "Gạo nếp với đậu xanh tăng giá mà chị không dám tăng giá xôi, sợ mất khách.",
   "Vợ em hay mua xôi chỗ chị đấy, lần nào cũng mua thêm một gói mang về cho em.",
   "Bán hàng mấy năm chị nhìn là biết ai đang có chuyện buồn. Em ăn no vào rồi tính.",
   "Con gái chị học giỏi lắm, chị chỉ mong nó học xong có công việc ổn định."],
  sang=["Ăn sáng chưa em? Chị còn nồi xôi lạc nóng đây."],
  fan="Con gái chị bảo em là streamer đang nổi, nó còn bắt chị xin chữ ký đấy.",
  nguy_hiem="Em ơi, sáng nay có hai người mua xôi hỏi chị nhà em ở đâu. Chị bảo không biết. Có chuyện gì thế em?")

r("hoa", "Cô Hoa", "nu", "trung", "tổ trưởng dân phố", "pho_nu_6", [0.6, 0.25, 0.3], [0.2, 0.2, 0.25], 1.0, ["food", "jewelry_shop"],
  [[8, 11, "di"], [15, 18, "tan_gau", "pho"], [19, 21, "di"]],
  "Cô là Hoa, tổ trưởng tổ dân phố. Có việc gì về giấy tờ, tạm trú thì tìm cô.",
  ["Chủ nhật này tổ mình tổng vệ sinh, nhà cháu nhớ cử người ra nhé.",
   "Phí vệ sinh tháng này nhà cháu chưa đóng đấy, có tiền thì đóng cho cô.",
   "Cô làm tổ trưởng mười năm, nhà ai có chuyện gì cô cũng biết.",
   "Chồng cô bảo cô lo việc thiên hạ hơn việc nhà, mà không lo thì ai lo.",
   "Cuối năm tổ mình có quà cho hộ khó khăn, nhà cháu có khó khăn gì thì báo cô.",
   "Thanh niên trong xóm giờ thất nghiệp nhiều quá, cô đang xin phường mở lớp học nghề."],
  fan="Nghe nói cháu làm cái nghề nói chuyện trên mạng có tiền à? Cô không hiểu lắm, nhưng làm ăn chân chính là được.",
  nguy_hiem="Cô nghe dân phố phản ánh có người lạ đứng trước nhà cháu. Có chuyện gì cô báo công an khu vực ngay.")

r("sau", "Bà Sáu", "nu", "gia", "bán vé số", "pho_nu_7", [0.62, 0.55, 0.7], [0.25, 0.22, 0.25], 0.7, ["food", "jewelry_shop", "tra_da"],
  [[7, 12, "di"], [14, 19, "di"]],
  "Bà là Sáu, bán vé số. Mua cho bà một tờ đi cháu, biết đâu trúng thì đổi đời.",
  ["Bà bán vé số hai mươi năm, chưa thấy ai trong xóm trúng giải đặc biệt.",
   "Con trai bà làm ở nhà máy, nghe nói nhà máy sắp lắp máy tự động.",
   "Chân bà đau, đi một vòng khu phố mất cả buổi sáng.",
   "Bà không cần nhiều, đủ tiền mua thuốc huyết áp là được.",
   "Cháu đừng có cờ bạc nhé, bà thấy nhiều người tán gia bại sản lắm rồi.",
   "Hồi trẻ bà gánh hàng rong khắp phố, giờ gánh không nổi nữa."],
  fan="Bà nghe tụi nhỏ nói cháu lên mạng nổi lắm. Nổi rồi thì mua giúp bà mấy tờ vé số nhé.",
  nguy_hiem="Cháu ơi, có mấy đứa lạ mặt hỏi bà nhà cháu. Bà già rồi nhưng không lẩm cẩm, bà không nói đâu.")

r("vy", "Em Vy", "nu", "tre", "sinh viên bán hàng online", "pho_nu_5", [0.95, 0.72, 0.8], [0.85, 0.85, 0.88], 1.3, ["jewelry_shop", "shop", "food"],
  [[9, 12, "di"], [14, 18, "di"], [19, 22, "tan_gau", "tra_da"]],
  "Em là Vy, sinh viên kinh tế năm hai, tối em hay livestream bán quần áo ạ.",
  ["Livestream bán hàng mệt lắm anh, nói ba tiếng liền mà chốt được có năm đơn.",
   "Anh cũng livestream à? Thế mình trao đổi kinh nghiệm đi, em đang muốn tăng mắt xem.",
   "Bạn cùng phòng em cứ bật đèn ngủ, em quay video phải ra hành lang.",
   "Tiệm vàng đầu phố có mẫu nhẫn bạc đẹp lắm, em đang để dành tiền mua.",
   "Mẹ em bảo con gái đừng thức khuya, mà livestream đông người xem nhất là sau mười giờ.",
   "Em đang học dùng AI viết mô tả sản phẩm, nhanh thật, nhưng nhiều khi nó viết sai bét."],
  fan="Trời ơi anh là streamer đấy hả! Em follow anh rồi nè, hôm nào mình live chung nha!",
  nguy_hiem="Anh ơi, em thấy có người quay video trước nhà anh, nhìn đáng sợ lắm. Anh cẩn thận nha.")

r("mai", "Chị Mai", "nu", "trung", "kế toán văn phòng", "pho_nu_9", [0.75, 0.82, 0.9], [0.15, 0.15, 0.2], 1.15, ["food", "jewelry_shop"],
  [[7, 8, "di"], [12, 13, "di"], [18, 20, "di"]],
  "Chị Mai, làm kế toán cho công ty ở phố trên. Chị ở dãy nhà đối diện em đấy.",
  ["Công ty chị vừa mua phần mềm AI làm sổ sách, sếp bảo từ giờ phòng chị giảm còn hai người.",
   "Chị nghe chuyện em bị cho nghỉ rồi. Chị cũng đang lo đến lượt mình.",
   "Chồng chị làm ca đêm, chị đi làm ca ngày, con gửi bà ngoại, cả nhà ít khi ăn cơm cùng nhau.",
   "Cuối tháng quyết toán, chị ở lại công ty đến chín giờ tối.",
   "Có khoản vay nào thì ghi chép rõ ràng ra em, nợ mà không sổ sách là rối lắm.",
   "Trưa nào chị cũng ăn cơm hộp chỗ quán chị Hằng, rẻ mà sạch."],
  fan="Bọn trong phòng chị hay mở em stream giờ nghỉ trưa đấy, ai cũng bảo em nói chuyện duyên.",
  nguy_hiem="Em ơi, chị đi làm về thấy hai người đứng lì trước cửa nhà em. Chị sợ quá đi đường vòng.")

r("thao", "Cô Thảo", "nu", "trung", "giáo viên tiểu học", "pho_nu_9", [0.88, 0.78, 0.6], [0.35, 0.3, 0.4], 1.0, ["food"],
  [[6, 7, "di"], [11, 13, "di"], [17, 20, "di"]],
  "Cô là Thảo, dạy lớp ba ở trường tiểu học cuối phố.",
  ["Học sinh bây giờ đứa nào cũng biết hỏi máy làm bài tập, cô phải kiểm tra trên lớp mới biết thật giả.",
   "Bốn mươi đứa một lớp, chấm bài mỏi cả tay.",
   "Chồng cô làm xa, cuối tuần mới về, cô vừa dạy học vừa trông hai đứa nhỏ.",
   "Có đứa trong lớp bảo lớn lên con làm streamer, cô chẳng biết khuyên sao.",
   "Phụ huynh bây giờ nhắn tin cho cô cả lúc mười một giờ đêm.",
   "Cháu chịu khó đọc sách đi, càng khó khăn càng phải học thêm."],
  fan="Học trò cô đứa nào cũng biết tên cháu, cháu nói năng cẩn thận nhé, các em nó bắt chước đấy.",
  nguy_hiem="Cô thấy có người đứng quanh nhà cháu từ chiều. Cháu cẩn thận, có gì gọi công an.")

r("hang", "Chị Hằng", "nu", "trung", "chủ quán cơm", "pho_nu_6", [0.85, 0.35, 0.3], [0.2, 0.18, 0.18], 1.0, ["food"],
  [[10, 14, "ban", "food"], [17, 21, "ban", "food"]],
  "Chị Hằng, quán cơm đầu ngõ là của chị. Đói thì vào ăn, cơm bình dân mà đầy đặn.",
  ["Chợ hôm nay thịt lên giá, chị cắt bớt lời chứ không bớt suất.",
   "Shipper đặt cơm suốt, cả trưa chị không kịp ngồi.",
   "Chồng chị phụ bếp, nấu ăn thì dở mà rửa bát thì nhanh, hehe.",
   "Ăn uống phải đủ bữa em ạ, đói thì nghĩ gì cũng thấy bế tắc.",
   "Em cứ ăn trước, khi nào khó khăn quá chị ghi sổ cho mấy bữa.",
   "Nghe bảo có nhà hàng dùng rô-bốt bưng đồ. Quán chị chắc phải trăm năm nữa."],
  fan="Lúc nào stream thì quảng cáo quán chị một câu nhé, chị bao một bữa.",
  nguy_hiem="Có mấy đứa vào quán hỏi về em, ăn xong còn không trả tiền. Chị nghĩ không phải người tử tế đâu.")

r("ngoc", "Em Ngọc", "nu", "tre", "nhân viên tiệm vàng", "pho_nu_8", [0.75, 0.1, 0.12], [0.12, 0.12, 0.14], 1.15, ["jewelry_shop", "food"],
  [[7, 8, "di"], [12, 13, "di"], [21, 22, "di"]],
  "Em là Ngọc, bán hàng ở tiệm vàng Kim Hoa. Anh có cần mua quà cho chị nhà thì qua em nhé.",
  ["Giá vàng tăng liên tục, khách bán nhiều hơn khách mua anh ạ.",
   "Đứng cả ngày trong tiệm mỏi chân lắm, được mỗi cái điều hòa mát.",
   "Mẹ em cứ giục lấy chồng, em mới hai ba tuổi thôi mà.",
   "Tặng vợ một chiếc nhẫn bạc thôi là chị ấy vui cả tuần đấy anh.",
   "Tiệm em có camera khắp nơi, trộm vào là bị bắt ngay.",
   "Em đang học thêm tiếng Hàn buổi tối, muốn đi làm bên đó."],
  fan="Anh ơi em xem anh live hôm qua, anh hát dở mà vui ghê!",
  nguy_hiem="Có người mang đồ đến tiệm bán và hỏi về anh, nói chuyện đáng sợ lắm. Anh cẩn thận nhé.")

r("lien", "Cô Liên", "nu", "gia", "thợ may", "pho_nu_7", [0.55, 0.45, 0.65], [0.3, 0.28, 0.3], 0.85, ["food", "jewelry_shop"],
  [[8, 11, "di"], [15, 18, "tan_gau", "pho"]],
  "Cô Liên, thợ may cuối ngõ. Quần áo rách, sửa gấu, thay khóa kéo thì mang qua cô.",
  ["Bây giờ người ta mua quần áo trên mạng, rẻ mà vứt đi, chẳng mấy ai đi may đo nữa.",
   "Cô may bốn mươi năm, mắt kém rồi xỏ kim phải nhờ cháu.",
   "Ông nhà cô mất sớm, cô nuôi ba đứa con bằng cái máy may này đấy.",
   "Áo cháu sứt chỉ ở vai rồi kìa, mang qua cô khâu cho, không lấy tiền.",
   "Hồi xưa cưới hỏi là phải may áo dài, giờ toàn đi thuê.",
   "Đi đâu cũng mặc ấm vào, trời trở gió dễ ốm lắm."],
  fan="Cháu lên mạng nổi rồi thì ăn mặc chỉn chu vào, cô may cho cái áo sơ mi mà mặc lên hình.",
  nguy_hiem="Cô thấy mấy người lạ cứ đi qua đi lại trước nhà cháu. Cô già rồi, nhìn là biết không phải người tốt.")

r("nhung", "Chị Nhung", "nu", "tre", "nội trợ, mẹ hai con nhỏ", "pho_nu_1", [0.55, 0.75, 0.6], [0.35, 0.35, 0.4], 1.0, ["food", "jewelry_shop"],
  [[8, 10, "di"], [16, 18, "tan_gau", "pho"]],
  "Chị Nhung, nhà ở ngay dãy giữa. Chị ở nhà trông hai đứa nhỏ, chồng chị chạy xe khách đường dài.",
  ["Thằng lớn nhà chị năm tuổi, nghịch không tả được, vừa đi được một lúc đã đập vỡ cái cốc.",
   "Sữa bột tăng giá, chồng chị chạy cả tuần mới đủ hai hộp.",
   "Chồng chị đi đường dài, cả tuần mới về một lần, chị một mình xoay xở hết.",
   "Vợ em hay sang nhà chị chơi, cô ấy hiền lắm, em đối xử tốt với cô ấy nhé.",
   "Chiều nào chị cũng đưa con ra đây chơi cho thoáng, ở trong phòng trọ bí lắm.",
   "Chị đang tính nhận may gia công ở nhà, vừa trông con vừa có thêm đồng ra đồng vào."],
  fan="Em làm streamer hả? Thằng lớn nhà chị cứ đòi xem em chơi game, chị phải giấu điện thoại.",
  nguy_hiem="Em ơi, chị thấy có người đứng hút thuốc trước cửa nhà em cả buổi. Chị sợ cho vợ em ở nhà một mình.")

r("trang", "Em Trang", "nu", "tre", "nhân viên quán cà phê", "pho_nu_3", [0.3, 0.3, 0.3], [0.18, 0.22, 0.4], 1.25, ["food", "shop"],
  [[6, 7, "di"], [14, 15, "di"], [22, 23, "di"]],
  "Em là Trang, pha chế ở quán cà phê bên kia đường. Anh qua uống em làm giảm giá cho.",
  ["Quán em vừa lắp máy pha cà phê tự động, chủ bảo sắp tới chỉ cần một người đứng quầy.",
   "Em làm hai ca, sáng ở quán, tối gia sư tiếng Anh cho một bé lớp năm.",
   "Bố mẹ em ở quê nuôi cá, mùa lũ vừa rồi mất trắng, em phải gửi tiền về.",
   "Cà phê muối quán em đang hot lắm, anh thử chưa?",
   "Làm quán lâu em nhìn mặt khách là biết ai đang buồn chuyện tiền bạc.",
   "Tối em về muộn, đi qua đường ngang dưới kia sợ lắm, toàn phải đi đường vòng."],
  fan="Anh là streamer đó hả? Quán em hay mở live của anh cho khách xem đấy, vui lắm!",
  nguy_hiem="Có mấy người ngồi quán em cả buổi nói chuyện về nhà anh, còn chụp ảnh nữa. Anh cẩn thận ạ.")

r("bich", "Bà Bích", "nu", "gia", "hàng xóm", "pho_nu_4", [0.45, 0.55, 0.72], [0.28, 0.25, 0.28], 0.75, ["food", "tra_da"],
  [[7, 10, "tan_gau", "pho"], [15, 18, "tan_gau", "pho"]],
  "Bà Bích, nhà ngay cạnh nhà cháu đây. Bà ở xóm này từ hồi cháu chưa đẻ.",
  ["Hôm qua bà nghe hai vợ chồng nhà cháu to tiếng. Vợ chồng có gì thì từ từ bảo nhau.",
   "Con dâu bà đi làm cả ngày, bà ở nhà trông cháu nội, chán lắm.",
   "Nhà bên kia mới có xe mới, chắc trúng mánh gì rồi, bà nghe người ta đồn.",
   "Cháu thức khuya lắm à? Đèn phòng cháu sáng đến ba bốn giờ sáng.",
   "Ông nhà bà ngày xưa làm thợ mộc, cái tủ nhà bà dùng bốn mươi năm vẫn tốt.",
   "Vợ cháu tốt nết, bà quý lắm, đừng để nó khổ nhé."],
  sang=["Sáng nay chợ có cá tươi, bà mua cho con dâu nấu canh chua."],
  fan="Bà nghe cả xóm bàn tán cháu lên mạng nổi tiếng. Thế thì phải khao cả xóm đấy nhé.",
  nguy_hiem="Bà nghe đồn cháu nợ người ta tiền à? Có mấy thằng mặt mũi dữ dằn hỏi bà nhà cháu. Bà sợ quá.")

r("yen", "Chị Yến", "nu", "trung", "y tá trực đêm", "pho_nu_10", [0.85, 0.9, 0.95], [0.85, 0.9, 0.95], 1.15, ["food"],
  [[8, 10, "di"], [16, 18, "di"]],
  "Chị Yến, y tá ở bệnh viện quận. Có ốm đau gì thì hỏi chị, đừng tự mua thuốc uống bừa.",
  ["Chị vừa hết ca đêm, mười hai tiếng đứng liên tục, giờ chỉ muốn ngủ.",
   "Thức khuya nhiều thì nhớ uống đủ nước, chị thấy em dạo này mặt xanh lắm.",
   "Bệnh viện mới đưa máy AI đọc phim chụp, nhanh thật, nhưng chăm bệnh nhân thì vẫn phải người.",
   "Chồng chị là kỹ sư, cũng đang lo bị cắt giảm. Nhà chị sống bằng lương y tá mấy tháng nay.",
   "Đừng nhịn đói để tiết kiệm, ốm ra thì tiền thuốc còn đắt hơn tiền ăn.",
   "Có hôm ca đêm chị tiếp ba ca cấp cứu vì bị đánh đòi nợ. Em đừng dây vào vay nóng nhé."],
  fan="Mấy bạn đồng nghiệp chị trực đêm hay xem em stream cho tỉnh ngủ đấy.",
  nguy_hiem="Em ơi, nếu ai đe dọa em thì báo công an ngay, đừng để bị thương rồi mới vào viện như mấy ca chị gặp.")

r("phuong", "Chị Phương", "nu", "trung", "công nhân may", "pho_nu_2", [0.25, 0.5, 0.7], [0.25, 0.25, 0.3], 1.05, ["food", "tra_da"],
  [[6, 7, "di"], [18, 21, "tan_gau", "pho"]],
  "Chị Phương, làm công nhân nhà máy may ở khu công nghiệp. Chị ở trọ dãy trên.",
  ["Nhà máy chị vừa lắp dây chuyền cắt vải tự động, cả tổ chị bị chuyển sang khâu khác.",
   "Tăng ca đến tám giờ tối mới được về, tháng nào cũng thế.",
   "Chồng chị làm phụ hồ, hai vợ chồng gom góp mãi mới đủ tiền gửi con về quê cho bà nuôi.",
   "Mắt chị cứ mỏi, may cả ngày dưới đèn tuýp.",
   "Tháng sau nhà máy đánh giá tay nghề, ai chậm là bị cắt hợp đồng.",
   "Chị chỉ mong đủ tiền về quê dựng cái nhà nhỏ, không phải đi thuê trọ nữa."],
  fan="Cả xưởng chị giờ nghỉ trưa toàn xem em stream, em làm chị cười chảy nước mắt.",
  nguy_hiem="Chị đi làm về thấy hai người lạ cứ nhìn vào nhà em. Có gì gọi chị, chị hô hàng xóm ra ngay.")

r("thuy", "Cô Thúy", "nu", "gia", "bán rau ở chợ", "pho_nu_10", [0.4, 0.62, 0.35], [0.3, 0.25, 0.22], 0.9, ["food"],
  [[5, 9, "di"], [16, 18, "tan_gau", "pho"]],
  "Cô Thúy bán rau ở chợ đầu phố. Rau nhà trồng, sạch lắm, bảo vợ cháu ra mua.",
  ["Sáng cô chở rau từ ngoại thành vào từ bốn giờ, đường xa mà xe cũ.",
   "Rau muống hôm nay non lắm, mười nghìn một mớ thôi.",
   "Siêu thị mở gần đây, khách của cô bớt hẳn đi.",
   "Ông nhà cô ở quê trồng rau, cô ra chợ bán, hai ông bà già cứ thế nuôi nhau.",
   "Ăn nhiều rau vào cháu, thức khuya mà toàn ăn mì tôm là hỏng người.",
   "Cuối chợ cô hay cho mấy đứa sinh viên rau thừa, chúng nó nghèo lắm."],
  fan="Cháu lên mạng nổi tiếng thì quảng cáo hộ cô hàng rau sạch, cô biếu cháu rau ăn cả tháng.",
  nguy_hiem="Cô nghe ở chợ người ta bảo có bọn đòi nợ đang tìm nhà cháu. Cẩn thận đấy cháu ơi.")


# ------------------------------------------------------------------ thêm 25 cư dân (khu phố đông hơn)
r("toan", "Anh Toàn", "nam", "tre", "bán bánh mì xe đẩy", "pho_nam_3", [0.95, 0.9, 0.85], [0.3, 0.32, 0.38], 1.0, ["food"],
  [[6, 10, "ban", "pho"], [15, 19, "ban", "pho"]],
  "Anh Toàn bánh mì đây. Pa tê nhà làm, trứng ốp la, ăn một cái no đến trưa.",
  ["Ba giờ sáng anh đã đi lấy bánh ở lò, về là đẩy xe ra luôn.",
   "Bánh mì mười lăm nghìn, thêm trứng hai mươi, anh để giá sinh viên.",
   "Vợ anh làm pa tê ngon lắm, khách quen toàn khen.",
   "Có hôm mưa to anh đứng cả buổi không bán được cái nào.",
   "Nghe bảo có máy bán bánh mì tự động ở trung tâm, anh không tin máy làm ngon bằng tay.",
   "Ăn đi rồi hẵng lo, bụng đói thì nghĩ gì cũng tắc."],
  fan="Em làm streamer hả? Hôm nào quảng cáo xe bánh mì anh một câu nhé, anh khao.",
  nguy_hiem="Sáng nay có mấy thằng mua bánh mì hỏi nhà em, nói chuyện không ra gì. Cẩn thận em ạ.")

r("hai", "Chú Hải", "nam", "trung", "chở hàng xe ba gác", "pho_nam_9", [0.4, 0.35, 0.3], [0.2, 0.2, 0.2], 1.0, ["shop", "food", "tra_da"],
  [[7, 11, "di"], [13, 17, "di"], [17, 19, "tan_gau", "tra_da"]],
  "Chú Hải, chở hàng ba gác. Chuyển nhà, chở đồ cồng kềnh cứ gọi chú.",
  ["Chở cái tủ lạnh lên tầng bốn không thang máy, lưng chú gãy đôi.",
   "Bây giờ người ta thuê xe tải nhỏ qua ứng dụng, ba gác như chú ít việc hẳn.",
   "Vợ chú bán hàng nước ở bến xe, hai vợ chồng chạy ăn từng bữa.",
   "Cháu mà chuyển nhà thì báo chú, chú lấy giá người quen.",
   "Hồi trẻ chú vác gạo ở chợ Long Biên, giờ vẫn còn sức chán.",
   "Đường phố bây giờ cấm ba gác nhiều giờ quá, chú toàn phải chạy lúc sáng sớm."],
  fan="Thằng con chú bảo cháu nổi tiếng trên mạng. Nổi rồi thì nhớ người quen nhé.",
  nguy_hiem="Có mấy thằng hỏi chú nhà cháu. Chú bảo không biết. Mặt bọn nó dữ lắm.")

r("duc", "Anh Đức", "nam", "trung", "kỹ sư xây dựng", "pho_nam_8", [0.85, 0.85, 0.82], [0.25, 0.28, 0.32], 1.2, ["food", "shop"],
  [[6, 7, "di"], [17, 20, "di"]],
  "Đức, kỹ sư công trình. Tôi làm ở dự án chung cư bên kia sông.",
  ["Công trường bỏ hoang trong ngõ là dự án cũ của công ty khác, móng làm ẩu lắm.",
   "Bây giờ bản vẽ có AI dựng, nhưng ra công trường vẫn phải người đội nắng.",
   "Vợ tôi đang mang bầu đứa thứ hai, tôi phải cố thêm việc ngoài giờ.",
   "Ông cần sửa nhà thì đừng thuê thợ không rõ nguồn, tôi giới thiệu cho.",
   "Tối nào về cũng tắc đường một tiếng, đời dân công trình là thế.",
   "Đi làm xa nhà, cả tuần chỉ gặp con được bữa tối."],
  fan="Ông stream vui đấy, mấy anh em công trường giờ nghỉ hay mở xem.",
  nguy_hiem="Ông đang dính chuyện gì à? Tôi thấy có người đứng canh trước nhà ông.")

r("tung", "Em Tùng", "nam", "tre", "sinh viên y", "pho_nam_5", [0.9, 0.92, 0.95], [0.3, 0.3, 0.32], 1.3, ["food", "shop"],
  [[6, 7, "di"], [12, 13, "di"], [18, 21, "tan_gau", "tra_da"]],
  "Em là Tùng, sinh viên y năm tư. Em ở trọ cùng dãy với Huy ạ.",
  ["Năm nay em đi trực viện, có đêm không được chợp mắt.",
   "Thức khuya nhiều thì nhớ ngủ bù anh ạ, tim mạch không đùa được đâu.",
   "Sách y cái nào cũng dày như cục gạch, mua mới thì không có tiền.",
   "Bố mẹ em ở quê bán rau nuôi em học, em không dám bỏ.",
   "AI chẩn đoán giờ giỏi thật, nhưng thầy em bảo người bệnh cần bác sĩ nắm tay.",
   "Em hay ra trà đá với Huy, nghe nó than đồ án cả tối."],
  fan="Anh ơi em xem anh stream lúc trực đêm, xem xong tỉnh ngủ hẳn!",
  nguy_hiem="Anh ơi nếu ai đánh anh thì vào viện ngay, đừng chịu đựng ở nhà. Em thấy có người lạ rình nhà anh.")

r("binh", "Anh Bình", "nam", "trung", "tài xế xe công nghệ", "pho_nam_6", [0.1, 0.45, 0.3], [0.15, 0.15, 0.18], 1.15, ["food", "tra_da"],
  [[10, 13, "di"], [20, 24, "di"]],
  "Bình, chạy xe công nghệ bốn bánh. Ngày ngủ đêm chạy cho đỡ tắc đường.",
  ["Xe này tôi trả góp, tháng nào cũng phải chạy đủ chỉ tiêu mới đủ tiền ngân hàng.",
   "Nghe nói hãng sắp thử xe tự lái, tài xế như tôi lo lắm.",
   "Đêm chở khách say đủ loại, có ông còn ngủ quên trên xe.",
   "Vợ tôi bảo bỏ nghề, mà bỏ thì lấy gì trả nợ xe.",
   "Đêm khuya đường ngang dưới kia hay có đứa chặn xe, tôi toàn đi đường vòng.",
   "Ông cần đi đâu đêm thì gọi tôi, đi bộ khuya không an toàn đâu."],
  toi=["Tôi chuẩn bị đi ca đêm, giờ này khách quán nhậu bắt đầu gọi xe."],
  fan="Hôm qua khách lên xe mở live của ông, tôi nghe mà cười suốt quãng đường.",
  nguy_hiem="Ông nợ ai à? Đêm qua tôi thấy xe máy đỗ trước nhà ông lâu lắm, hai thằng hút thuốc.")

r("khai", "Ông Khải", "nam", "gia", "thợ sửa đồng hồ", "pho_nam_4", [0.5, 0.5, 0.45], [0.3, 0.28, 0.25], 0.75, ["jewelry_shop"],
  [[8, 11, "ban", "jewelry_shop"], [14, 17, "ban", "jewelry_shop"]],
  "Ông Khải, sửa đồng hồ ngồi cạnh tiệm vàng năm mươi năm nay.",
  ["Đồng hồ cháu đeo là đồng hồ điện tử à? Ông chỉ sửa đồng hồ cơ thôi.",
   "Bây giờ ai cũng xem giờ trên điện thoại, cả ngày ông sửa được hai cái.",
   "Cái đồng hồ cơ tốt đeo được ba đời người, đồ bây giờ hai năm là hỏng.",
   "Mắt ông kém rồi, phải đeo kính lúp mới thấy bánh răng.",
   "Thời gian là thứ quý nhất cháu ạ, mất tiền còn kiếm lại được.",
   "Con trai ông không theo nghề, nghề này chắc hết ở đời ông."],
  fan="Cháu nổi tiếng rồi thì đeo cái đồng hồ cho tử tế, ông sửa cho một cái cơ cũ mà đẹp.",
  nguy_hiem="Ông ngồi đây nhìn thấy hết, mấy đứa lạ cứ đi qua đi lại trước nhà cháu. Cháu cẩn thận.")

r("lam", "Anh Lâm", "nam", "tre", "nhạc công đám cưới", "pho_nam_10", [0.15, 0.12, 0.12], [0.12, 0.12, 0.14], 1.1, ["food", "casino", "tra_da"],
  [[10, 13, "di"], [15, 18, "di"], [20, 23, "tan_gau", "tra_da"]],
  "Lâm, chơi đàn organ đám cưới. Mùa cưới anh chạy ba bốn đám một ngày.",
  ["Giờ đám cưới thuê loa với nhạc thu sẵn nhiều, anh em nhạc công ít show hẳn.",
   "Hôm qua đám cưới nhà ông Năm, à nhầm, nhà bà Năm cho con gái... thôi anh nhớ nhầm rồi.",
   "Anh chơi đàn từ năm tám tuổi, giờ chỉ được mỗi nghề này.",
   "Mùa mưa ít đám, anh đi dạy đàn cho trẻ con thêm.",
   "Có hôm anh đánh đàn mà cô dâu chú rể cãi nhau ngay trên sân khấu, khổ.",
   "Chú stream thì cần nhạc nền không? Anh làm cho mấy bài không bản quyền."],
  fan="Hôm nào chú live anh vào đánh đàn làm khách mời nhé, đảm bảo đông người xem.",
  nguy_hiem="Ở quán bi-a anh nghe mấy đứa nói chuyện đi đòi nợ ai đó trong ngõ mình, nghe như nhà chú.")

r("hoa_qua", "Chú Hòa", "nam", "trung", "bán hoa quả", "pho_nam_2", [0.75, 0.55, 0.25], [0.25, 0.22, 0.2], 0.9, ["food"],
  [[7, 12, "ban", "pho"], [15, 20, "ban", "pho"]],
  "Chú Hòa bán hoa quả xe đẩy. Xoài cát, ổi, dưa hấu, ngọt lịm.",
  ["Xoài hôm nay ngọt lắm, chú bán rẻ cho cháu.",
   "Hàng hoa quả bây giờ khách đặt trên mạng nhiều, chú bán chậm hẳn.",
   "Vợ chú ở quê trồng ổi, mùa nào chú chở ra bán mùa ấy.",
   "Nắng thế này mà đứng cả ngày, chú đen như cột nhà cháy.",
   "Mua quả gì về cho vợ đi cháu, đàn ông phải biết mua quà vặt cho vợ.",
   "Chiều nào chú cũng ra đây, khách quen toàn mua chịu."],
  fan="Hôm nào cháu live thì ăn hoa quả chú bán nhé, chú tặng một cân xoài.",
  nguy_hiem="Có mấy đứa mua ổi hỏi chú cháu ở đâu, chú thấy không phải người tốt. Cẩn thận đấy.")

r("kien", "Em Kiên", "nam", "tre", "nhân viên giao gas", "pho_nam_1", [0.2, 0.35, 0.65], [0.2, 0.22, 0.28], 1.45, ["shop", "food"],
  [[8, 12, "di"], [14, 19, "di"]],
  "Em là Kiên, giao gas cho cả khu này. Nhà anh hết gas cứ gọi em.",
  ["Vác bình gas lên tầng năm mà không có thang máy, chân em run cầm cập.",
   "Giá gas tăng mấy lần rồi, khách cứ hỏi em như em quyết được giá.",
   "Em định học thêm sửa điện lạnh, có nghề phụ cho chắc.",
   "Người yêu em ở quê, em gom tiền cuối năm về cưới.",
   "Bếp nhà anh mà có mùi gas là khóa van mở cửa ngay nhé, đừng bật quạt.",
   "Hôm nay em giao hai mươi bình rồi, còn năm bình nữa."],
  fan="Anh là streamer phải không? Em xem anh chơi game hôm trước, anh chơi lầy thật!",
  nguy_hiem="Anh ơi em đi giao gas thấy có hai người đứng trước nhà anh mãi không đi.")

r("vinh", "Anh Vinh", "nam", "trung", "công an khu vực", "pho_nam_8", [0.35, 0.42, 0.3], [0.3, 0.35, 0.28], 1.0, ["food", "jewelry_shop", "casino"],
  [[8, 11, "di"], [14, 17, "di"], [19, 22, "di"]],
  "Vinh, cảnh sát khu vực phường này. Có việc gì về an ninh cứ báo tôi.",
  ["Dạo này khu mình có mấy vụ trấn lột ban đêm ở đường ngang dưới, anh đi lại cẩn thận.",
   "Vay tín dụng đen là trái luật đấy, bị đe dọa thì báo công an ngay, đừng giấu.",
   "Phường đang lắp thêm camera đầu ngõ, chắc tháng sau xong.",
   "Vợ tôi làm y tá, hai vợ chồng đều trực đêm, con gửi ông bà.",
   "Đừng mua đồ không rõ nguồn gốc, nhiều đồ trộm cắp bán rẻ lắm.",
   "Câu lạc bộ bi-a cuối phố chúng tôi đang để ý, có gì anh báo."],
  fan="Anh nổi trên mạng rồi đấy, phát ngôn cẩn thận, nói đúng pháp luật nhé.",
  nguy_hiem="Tôi nghe dân phản ánh có người đe dọa nhà anh. Anh lên phường trình báo, chúng tôi xử lý.")

r("dat", "Ông Đạt", "nam", "gia", "xem tướng đầu ngõ", "pho_nam_7", [0.6, 0.15, 0.12], [0.2, 0.18, 0.16], 0.7, ["tra_da"],
  [[8, 12, "ban", "tra_da"], [15, 18, "ban", "tra_da"]],
  "Ông Đạt, xem tướng đầu ngõ. Ngồi xuống ông xem cho, không lấy tiền.",
  ["Tướng cháu trán cao, sau này giàu, nhưng phải qua một cái hạn lớn đã.",
   "Ông xem tướng bốn mươi năm, giờ người ta xem bói trên điện thoại hết.",
   "Năm nay cháu phạm tuổi gì không biết, nhưng thấy mặt cháu lo nghĩ nhiều quá.",
   "Tiền đến rồi tiền đi, người còn là còn tất cả.",
   "Bà nhà ông bảo ông nói dối kiếm tiền, ông bảo ông nói cho người ta có hy vọng.",
   "Cháu đi đường tối nay đừng qua đường ngang dưới kia, ông thấy không lành."],
  fan="Ông đã bảo mà, tướng cháu là tướng nổi danh. Nổi rồi nhớ ông nhé.",
  nguy_hiem="Ông xem sắc mặt cháu có sát khí đè lên. Có người đang nhắm vào nhà cháu đấy, đề phòng.")

r("son", "Anh Sơn", "nam", "trung", "đầu bếp nhà hàng", "pho_nam_9", [0.95, 0.95, 0.95], [0.15, 0.15, 0.17], 1.1, ["food"],
  [[9, 10, "di"], [14, 16, "tan_gau", "tra_da"], [22, 24, "di"]],
  "Sơn, đầu bếp nhà hàng ở phố trên. Ca chiều tối, khuya mới về.",
  ["Nhà hàng chỗ anh vừa mua rô-bốt rửa bát, phụ bếp nghỉ hai người.",
   "Nấu ăn cả ngày cho khách mà về nhà toàn ăn mì tôm, buồn cười không.",
   "Vợ anh bảo anh nấu ở nhà hàng ngon mà ở nhà thì lười.",
   "Bếp nóng năm mươi độ, đứng tám tiếng là người bã ra.",
   "Muốn ăn ngon mà rẻ thì ra quán chị Hằng, anh là đầu bếp mà vẫn khen.",
   "Anh đang để dành tiền mở quán phở riêng, chắc vài năm nữa."],
  toi=["Anh vừa tan ca, khuya rồi mà mùi bếp vẫn bám đầy người."],
  fan="Lúc nào stream nấu ăn thì gọi anh, anh dạy món đặc biệt.",
  nguy_hiem="Đi làm khuya về anh thấy có người đứng trong bóng tối trước nhà chú. Cẩn thận đấy.")

r("loi", "Chú Lợi", "nam", "gia", "lái xe buýt về hưu", "pho_nam_4", [0.3, 0.4, 0.55], [0.25, 0.25, 0.27], 0.85, ["tra_da", "food"],
  [[7, 9, "di"], [9, 11, "tan_gau", "tra_da"], [16, 18, "di"]],
  "Chú Lợi, lái xe buýt ba mươi năm, mới về hưu năm ngoái.",
  ["Tuyến xe buýt chú chạy giờ thành xe điện rồi, còn nghe nói sắp tự lái.",
   "Ba mươi năm cầm vô lăng, giờ ngồi không chân tay cứ bứt rứt.",
   "Cháu đi xe buýt mà tiết kiệm, đừng đi xe ôm suốt tốn tiền.",
   "Vợ chú dắt chú đi tập dưỡng sinh mỗi sáng, chú lười mà không dám trốn.",
   "Ngày xưa xe buýt đông như nêm, giờ thanh niên toàn đi xe máy.",
   "Ván cờ chiều nay chú hẹn ông Tâm, cháu ra xem không?"],
  fan="Cháu chú bảo cháu nổi tiếng trên mạng. Hay đấy, chú cũng tập xem thử.",
  nguy_hiem="Chú thấy có thằng lạ chụp ảnh nhà cháu. Chú quát nó thì nó bỏ đi.")

r("thu", "Chị Thu", "nu", "trung", "bán nước mía", "pho_nu_6", [0.3, 0.6, 0.35], [0.25, 0.25, 0.28], 1.0, ["food"],
  [[9, 13, "ban", "pho"], [14, 19, "ban", "pho"]],
  "Chị Thu bán nước mía. Mía ép tắc, mát rượi, mười nghìn một cốc.",
  ["Trời nóng thì chị bán chạy, trời mưa thì ngồi chơi cả ngày.",
   "Máy ép mía chị mua trả góp, còn sáu tháng nữa mới hết nợ.",
   "Chồng chị đi phụ hồ, hai vợ chồng góp gạo thổi cơm chung.",
   "Uống cốc nước mía đi em, mặt em mệt mỏi lắm.",
   "Mía phải lấy ở Hòa Bình mới ngọt, mía chỗ khác nhạt thếch.",
   "Con chị học lớp sáu, nó bảo lớn lên làm streamer, chị lo lắm."],
  fan="Em là streamer à? Con chị mê em lắm, hôm nào cho nó chụp ảnh nhé.",
  nguy_hiem="Có hai người uống nước mía cứ hỏi chị nhà em, chị thấy sợ. Em có nợ ai không?")

r("duyen", "Cô Duyên", "nu", "trung", "bán quần áo ở chợ", "pho_nu_9", [0.8, 0.3, 0.5], [0.2, 0.2, 0.24], 1.0, ["jewelry_shop", "food"],
  [[6, 7, "di"], [17, 20, "di"]],
  "Cô Duyên, sạp quần áo ở chợ đầu phố. Cháu cần áo sơ mi tử tế thì qua cô.",
  ["Bây giờ người ta mua quần áo trên mạng, sạp cô vắng như chùa bà đanh.",
   "Cô cũng tập livestream bán hàng mà nói được dăm câu là cứng họng.",
   "Chồng cô làm thợ mộc, nhà cô toàn bàn ghế ông ấy tự đóng.",
   "Quần áo rẻ trên mạng mặc vài lần là bai, cháu đừng ham.",
   "Cuối năm cô nhập hàng Tết, phải vay vốn mới đủ.",
   "Cháu dạy cô làm livestream được không? Cô trả công."],
  fan="Cháu live hay thế, hôm nào giới thiệu sạp cô một câu nhé, cô biếu cái áo.",
  nguy_hiem="Ở chợ người ta đồn có bọn đòi nợ đang tìm cháu. Cẩn thận nhé cháu.")

r("ha", "Em Hà", "nu", "tre", "sinh viên sư phạm", "pho_nu_8", [0.98, 0.95, 0.85], [0.3, 0.35, 0.55], 1.25, ["food", "shop"],
  [[6, 7, "di"], [11, 13, "di"], [17, 21, "tan_gau", "tra_da"]],
  "Em là Hà, sinh viên sư phạm toán. Em đi gia sư buổi tối anh ạ.",
  ["Em dạy kèm hai bé lớp chín, phụ huynh trả lương theo buổi.",
   "Bây giờ học sinh hỏi máy cách giải, em phải dạy các em tự nghĩ trước.",
   "Em định ra trường về quê dạy học, ở thành phố đắt đỏ quá.",
   "Tối nào em cũng ra trà đá ngồi với Vy, nghe nó kể chuyện livestream.",
   "Mẹ em bảo con gái đi dạy là ổn định nhất, em cũng mong thế.",
   "Anh có biết chỗ nào bán sách cũ không? Sách tham khảo mới đắt lắm."],
  fan="Anh là streamer mà Vy hay nhắc đúng không? Em xem rồi, vui thật!",
  nguy_hiem="Anh ơi, em đi dạy về thấy có hai người đứng nhìn vào nhà anh, em sợ quá.")

r("loan", "Chị Loan", "nu", "trung", "thợ làm tóc", "pho_nu_10", [0.9, 0.55, 0.7], [0.15, 0.15, 0.18], 1.05, ["jewelry_shop", "food"],
  [[9, 10, "di"], [12, 14, "tan_gau", "pho"], [19, 21, "di"]],
  "Chị Loan, tiệm tóc cuối ngõ. Tóc em dài rồi đấy, qua chị cắt cho gọn.",
  ["Cắt tóc nam ba mươi nghìn, gội đầu thêm hai mươi, rẻ nhất phố.",
   "Ngồi tiệm tóc là nghe đủ chuyện thiên hạ, chị biết hết.",
   "Chồng chị đi xuất khẩu lao động Nhật, năm năm mới về một lần.",
   "Lên hình mà tóc tai bù xù là khán giả bỏ đi đấy em.",
   "Bây giờ có ứng dụng thử kiểu tóc trên điện thoại, khách mang đến bảo chị cắt y hệt.",
   "Vợ em hay qua chị gội đầu, cô ấy hiền mà ít nói lắm."],
  fan="Lên hình nhiều thì qua chị cắt tóc miễn phí, đổi lại nhắc tên tiệm chị nhé.",
  nguy_hiem="Khách ngồi tiệm chị kể có bọn đòi nợ thuê đang tìm nhà ai trong ngõ. Chị nghĩ là em đấy.")

r("tam_ba", "Bà Tám", "nu", "gia", "nhặt ve chai", "pho_nu_7", [0.5, 0.48, 0.42], [0.3, 0.28, 0.25], 0.65, ["food"],
  [[5, 9, "di"], [16, 19, "di"]],
  "Bà Tám nhặt ve chai. Nhà cháu có vỏ chai, giấy vụn thì để dành cho bà nhé.",
  ["Bà nhặt cả buổi được ba chục nghìn, đủ mua gạo.",
   "Chú Tư ve chai mua giá công bằng lắm, bà toàn bán cho chú ấy.",
   "Con bà mất sớm, bà nuôi đứa cháu nội đang đi học.",
   "Đống rác đầu ngõ hay có đồ người ta vứt mà vẫn dùng được, cháu thử bới xem.",
   "Bà đi bộ cả ngày quen rồi, ngồi một chỗ lại ốm.",
   "Thời buổi khó khăn, ai cũng phải chịu khó thôi cháu ạ."],
  fan="Cháu nổi tiếng rồi mà vẫn chào bà, cháu ngoan lắm.",
  nguy_hiem="Bà đi nhặt ve chai đêm qua thấy hai thằng rình trước nhà cháu. Bà sợ không dám đi qua.")

r("oanh", "Chị Oanh", "nu", "trung", "xe ôm công nghệ", "pho_nu_10", [0.1, 0.55, 0.2], [0.15, 0.15, 0.17], 1.4, ["food", "tra_da"],
  [[7, 11, "di"], [16, 21, "di"]],
  "Chị Oanh, chạy xe ôm công nghệ. Phụ nữ chạy xe nhưng không thua đàn ông đâu nhé.",
  ["Chồng chị ốm nằm nhà hai năm nay, chị chạy xe nuôi cả nhà.",
   "Khách nữ hay chọn chị vì yên tâm hơn, nên chị cũng có đơn đều.",
   "Mưa thì chị mặc áo mưa chạy tiếp, nghỉ một ngày là thiếu tiền thuốc cho chồng.",
   "Ứng dụng cứ cắt chiết khấu, chạy nhiều mà tiền về chẳng bao nhiêu.",
   "Em đừng nản, chị khổ hơn em nhiều mà vẫn sống được.",
   "Anh Hùng xe ôm truyền thống cứ trêu chị là cướp khách, hehe."],
  fan="Khách lên xe chị toàn bàn về em, em nổi thật rồi đấy.",
  nguy_hiem="Chị chở khách qua thấy có người đứng rình nhà em, chị chụp được biển số xe rồi, cần thì chị đưa.")

r("my", "Em My", "nu", "tre", "nhân viên siêu thị", "pho_nu_3", [0.9, 0.2, 0.2], [0.15, 0.15, 0.18], 1.2, ["food", "jewelry_shop"],
  [[6, 7, "di"], [15, 16, "di"], [21, 23, "di"]],
  "Em là My, thu ngân siêu thị mini đầu phố ạ.",
  ["Siêu thị em mới lắp quầy tự thanh toán, em sợ sắp bị cho nghỉ.",
   "Ca tối em về lúc mười giờ, đi qua ngõ tối sợ lắm.",
   "Em gửi tiền về quê cho em trai đi học, còn lại không đủ tiêu.",
   "Hàng giảm giá cuối ngày ở siêu thị rẻ lắm, anh ghé mua đi.",
   "Em đang học kế toán buổi tối, mong có việc ổn định hơn.",
   "Khách khó tính mắng em vì máy quẹt thẻ lỗi, em cũng đâu làm gì được."],
  fan="Anh là streamer đúng không ạ? Đồng nghiệp em mê anh lắm!",
  nguy_hiem="Anh ơi tối qua em về muộn thấy có người cầm gậy đứng gần nhà anh. Anh báo công an đi.")

r("hien", "Cô Hiền", "nu", "trung", "chủ tạp hóa", "pho_nu_2", [0.65, 0.75, 0.5], [0.25, 0.22, 0.25], 0.95, ["food"],
  [[7, 12, "tan_gau", "pho"], [15, 20, "tan_gau", "pho"]],
  "Cô Hiền, tạp hóa đầu dãy. Mì tôm, nước mắm, trứng, cái gì cũng có.",
  ["Cửa hàng tiện lợi mở bên kia đường, tạp hóa cô vắng hẳn.",
   "Cô cho cả xóm ghi sổ nợ, nhiều nhà nợ cả năm chưa trả.",
   "Chồng cô ngồi trông hàng thì toàn ngủ gật, cô phải tự làm hết.",
   "Mì tôm dạo này bán chạy lắm, ai cũng thắt lưng buộc bụng.",
   "Cháu cần gì cứ lấy trước, cuối tháng trả cô cũng được.",
   "Hồi xưa cả phố mua hàng chỗ cô, giờ toàn đặt trên mạng."],
  fan="Hôm nào cháu stream thì cầm gói mì của tạp hóa cô lên hình nhé, hihi.",
  nguy_hiem="Có người đến tạp hóa hỏi cô cháu đi làm về lúc mấy giờ. Cô không nói, nhưng cháu cẩn thận.")

r("ngan", "Chị Ngân", "nu", "tre", "môi giới bất động sản", "pho_nu_5", [0.95, 0.95, 0.95], [0.1, 0.1, 0.12], 1.3, ["jewelry_shop", "food"],
  [[8, 10, "di"], [13, 15, "di"], [17, 19, "di"]],
  "Ngân, môi giới nhà đất. Anh muốn thuê nhà rộng hơn thì để em tìm cho.",
  ["Nhà mặt phố bên kia đang cho thuê, rộng gấp đôi phòng trọ anh mà giá mềm.",
   "Thị trường dạo này đóng băng, cả tháng em chưa chốt được căn nào.",
   "Em đi xem nhà với khách cả ngày, đôi giày cao gót mòn vẹt.",
   "Giá đất khu này lên mạnh lắm, ai có nhà ở đây là giàu rồi.",
   "Bà Năm chủ trọ của anh có cả dãy trọ, bà ấy giàu ngầm đấy.",
   "Khi nào anh kiếm được tiền, em giới thiệu căn hộ trả góp."],
  fan="Anh nổi tiếng thì dọn ra nhà mặt phố đi, em lo hết thủ tục cho!",
  nguy_hiem="Anh ơi có người hỏi em về nhà anh, bảo là đến xiết đồ. Anh có chuyện gì thế?")

r("chin", "Bà Chín", "nu", "gia", "bán chè", "pho_nu_4", [0.75, 0.65, 0.4], [0.25, 0.22, 0.2], 0.7, ["food"],
  [[14, 21, "ban", "pho"]],
  "Bà Chín bán chè. Chè đỗ đen, chè bưởi, chè khúc bạch, ăn một cốc cho mát.",
  ["Bà bán chè từ năm mười tám tuổi, giờ đã bảy mươi.",
   "Chè bà nấu bằng đường phèn, không dùng đường hóa học đâu.",
   "Chiều nào học sinh tan học cũng ghé, bà vui lắm.",
   "Con gái bà bảo bà nghỉ đi, nhưng nghỉ thì bà buồn chết.",
   "Ăn chè đỗ đen mát gan, cháu thức khuya ăn vào cho đỡ nóng.",
   "Ông nhà bà ngày xưa cũng đi bộ đội cùng ông Lực đấy."],
  fan="Cháu nổi tiếng rồi đấy à? Ăn chè bà mời, không lấy tiền.",
  nguy_hiem="Mấy đứa lạ ăn chè chỗ bà cứ hỏi nhà cháu. Bà thấy chúng nó không tử tế.")

r("thu_spa", "Em Thư", "nu", "tre", "nhân viên spa", "pho_nu_1", [0.95, 0.75, 0.85], [0.9, 0.9, 0.92], 1.2, ["jewelry_shop", "food"],
  [[9, 10, "di"], [13, 14, "di"], [20, 22, "di"]],
  "Em là Thư, làm ở tiệm spa trên phố ạ.",
  ["Spa em giờ có máy massage tự động, khách lại thích người làm hơn.",
   "Đứng làm cả ngày, tối về em chỉ muốn nằm.",
   "Em đang tiết kiệm học thêm chứng chỉ chăm sóc da.",
   "Thức khuya nhiều da xấu lắm anh, anh nhìn quầng thâm mắt kìa.",
   "Mẹ em bán bún ở quê, em lên thành phố được ba năm.",
   "Tiệm em có khuyến mãi gội đầu dưỡng sinh, anh rủ chị nhà qua thử."],
  fan="Anh là streamer phải không? Đồng nghiệp em xem anh cả tối!",
  nguy_hiem="Có mấy anh xăm trổ hỏi em về nhà anh, em sợ không dám trả lời.")

r("dung_lc", "Chị Dung", "nu", "trung", "lao công quét đường", "pho_nu_6", [0.95, 0.55, 0.1], [0.95, 0.55, 0.1], 0.85, ["food"],
  [[5, 7, "di"], [19, 24, "di"]],
  "Chị Dung, công nhân vệ sinh. Đêm nào chị cũng quét con phố này.",
  ["Đêm chị quét đường từ bảy giờ tối đến nửa đêm, sáng lại đi chợ cho cả nhà.",
   "Người ta vứt rác bừa bãi lắm em ạ, quét chỗ này chỗ kia lại bẩn.",
   "Nghe bảo sắp có xe quét đường tự động, chị không biết rồi làm gì.",
   "Chồng chị bán xôi sáng với chị Lan đấy, à không, chồng chị làm bảo vệ.",
   "Đêm khuya đường ngang dưới kia có bọn trấn lột, chị quét đến đó là sợ.",
   "Em đi về sớm đi, khuya rồi ngoài đường không an toàn đâu."],
  toi=["Chị bắt đầu ca quét rồi, đêm nay gió to rác bay đầy đường."],
  fan="Chị quét đường mà nghe tiếng em stream từ nhà vọng ra, vui ghê.",
  nguy_hiem="Đêm qua chị quét đường thấy hai đứa đứng rình nhà em đến tận khuya. Báo công an đi em.")

assert len(C) == 55, len(C)
for c in C:
    if c['id'] == 'nam':
        c['hoa'] = [[0.5, 0.16, 0.2], 0.65, 30]
        c['lich'] = []   # lịch riêng trong main.gd (_lich_ba_nam)
ids = [c["id"] for c in C]; assert len(set(ids)) == 55
json.dump({"cu_dan": C}, open(OUT_JSON, "w"), ensure_ascii=False, indent=1)
print(sum(c["gioi"]=="nam" for c in C), "nam")
import collections; print(collections.Counter(c["model"] for c in C))

# ---- cân số người ngoài phố theo giờ (thêm các đoạn "đi lại" ngắn cho người đang rảnh giờ đó)
import random as _rd
_R = _rd.Random(60)
MUC = {h: 48 for h in range(7, 21)}
MUC.update({6: 25, 21: 18, 22: 12, 23: 6})
def co_mat(c, h):
    return any(e[0] <= h < e[1] for e in c["lich"])
def dem(h):
    return sum(co_mat(c, h) for c in C)
for h in sorted(MUC):
    ung = [c for c in C if not co_mat(c, h) and c['id'] != 'nam']
    if h >= 22:
        ung = [c for c in ung if c["tuoi"] != "gia"]       # người già không ra đường khuya
    _R.shuffle(ung)
    for c in ung:
        if dem(h) >= MUC[h]:
            break
        dai = 1 if h >= 21 else _R.choice([1, 2])
        c["lich"].append([h, min(24, h + dai), "di"])
for c in C:
    c["lich"].sort(key=lambda e: e[0])
json.dump({"cu_dan": C}, open(OUT_JSON, "w"), ensure_ascii=False, indent=1)
print(" ".join("%d:%d" % (h, dem(h)) for h in range(5, 24)))
