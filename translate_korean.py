#!/usr/bin/env python3
"""
Korean driving test translator v4.
Translates full Korean sentences to uz/ru/vi by:
1. Replacing known compound terms (longest first)
2. Replacing known single words
3. Replacing grammatical particles with target language equivalents
4. Cleaning up remaining Korean characters
"""

import json
import re

# ============================================================
# COMPOUND TERMS (longest first, matched before single words)
# Format: (Korean, Uzbek, Russian, Vietnamese)
# ============================================================
COMPOUNDS = [
    # Legal references
    ("도로교통법시행규칙상", "Yo'l harakati qoidalariga ko'ra", "По правилам дорожного движения", "Theo quy tắc giao thông"),
    ("도로교통법시행규칙", "Yo'l harakati qoidalari", "Правила дорожного движения", "Quy tắc giao thông"),
    ("도로교통법령상", "Yo'l harakati qonuniga ko'ra", "По закону о дорожном движении", "Theo luật giao thông"),
    ("도로교통법상", "Yo'l harakati qonuniga ko'ra", "По закону о дорожном движении", "Theo luật giao thông"),
    ("도로교통법령", "Yo'l harakati qonunchiligi", "Закон о дорожном движении", "Luật giao thông"),
    ("도로교통법", "Yo'l harakati qonuni", "Закон о дорожном движении", "Luật giao thông"),
    ("교통법규", "yo'l harakati qoidalari", "правила дорожного движения", "quy tắc giao thông"),
    ("운수사업법", "transport xizmati qonuni", "закон о транспорте", "luật vận tải"),

    # License types
    ("모바일운전면허증", "mobil haydovchilik guvohnomasi", "мобильное вод. удостоверение", "bằng lái di động"),
    ("국제운전면허증", "xalqaro haydovchilik guvohnomasi", "международные вод. права", "bằng lái quốc tế"),
    ("연습운전면허", "mashq guvohnomasi", "учебные права", "bằng tập lái"),
    ("원동기장치자전거면허", "moped guvohnomasi", "права на мопед", "bằng lái gắn máy"),
    ("운전면허시험장", "guvohnoma imtihon markazi", "экзаменационный центр", "trung tâm sát hạch"),
    ("운전면허증", "haydovchilik guvohnomasi", "вод. удостоверение", "bằng lái xe"),
    ("면허취소 처분", "guvohnomani bekor qilish qarori", "решение о лишении прав", "quyết định thu hồi bằng"),
    ("면허정지 처분", "guvohnomani to'xtatish qarori", "решение о приостановке прав", "quyết định đình chỉ bằng"),
    ("운전면허", "haydovchilik guvohnomasi", "водительские права", "giấy phép lái xe"),
    ("면허취소", "guvohnomani bekor qilish", "лишение прав", "thu hồi bằng"),
    ("면허정지", "guvohnomani to'xtatish", "приостановка прав", "đình chỉ bằng"),

    # License categories
    ("제1종 대형면허", "1-toifa katta guvohnoma", "права 1-й кат.(большие)", "bằng loại 1 hạng nặng"),
    ("제1종 보통면허", "1-toifa oddiy guvohnoma", "права 1-й кат.(обычные)", "bằng loại 1 thường"),
    ("제1종 소형면허", "1-toifa kichik guvohnoma", "права 1-й кат.(малые)", "bằng loại 1 nhỏ"),
    ("제2종 보통면허", "2-toifa oddiy guvohnoma", "права 2-й кат.(обычные)", "bằng loại 2 thường"),
    ("제2종 소형면허", "2-toifa kichik guvohnoma", "права 2-й кат.(малые)", "bằng loại 2 nhỏ"),
    ("제1종 특수면허", "1-toifa maxsus guvohnoma", "права 1-й кат.(спец.)", "bằng loại 1 đặc biệt"),
    ("제2종 특수면허", "2-toifa maxsus guvohnoma", "права 2-й кат.(спец.)", "bằng loại 2 đặc biệt"),

    # Vehicle types
    ("개인형 이동장치", "shaxsiy transport vositasi", "средство индивид. мобильности", "phương tiện cá nhân"),
    ("원동기장치자전거", "moped", "мопед", "xe gắn máy"),
    ("긴급 승합자동차", "tez yordam avtobusi", "экстренный автобус", "xe khách khẩn cấp"),
    ("대형승합자동차", "katta avtobus", "большой автобус", "xe khách lớn"),
    ("긴급자동차", "tez yordam mashinasi", "экстренный автомобиль", "xe khẩn cấp"),
    ("피견인자동차", "tirkamacha", "прицеп", "xe được kéo"),
    ("견인자동차", "tirkama tortuvchi", "тягач", "xe kéo"),
    ("승합자동차", "avtobus", "автобус", "xe khách"),
    ("승용자동차", "yengil avtomobil", "легковой автомобиль", "xe con"),
    ("화물자동차", "yuk mashinasi", "грузовой автомобиль", "xe tải"),
    ("특수자동차", "maxsus avtomobil", "специальный автомобиль", "xe đặc biệt"),
    ("이륜자동차", "ikki g'ildirakli transport", "двухколёсное ТС", "xe hai bánh"),
    ("전기자동차", "elektromobil", "электромобиль", "xe điện"),
    ("수소자동차", "vodorod avtomobili", "водородный автомобиль", "xe hydro"),
    ("자동차전용도로", "avtomobillar uchun yo'l", "дорога для автомобилей", "đường dành cho ô tô"),
    ("자동차등", "avtomobil va boshqalar", "автомобиль и пр.", "ô tô v.v."),

    # Road features
    ("어린이보호구역", "bolalar himoya zonasi", "зона защиты детей", "khu vực bảo vệ trẻ em"),
    ("노인보호구역", "keksalar himoya zonasi", "зона защиты пожилых", "khu vực bảo vệ người già"),
    ("장애인보호구역", "nogironlar himoya zonasi", "зона защиты инвалидов", "khu vực bảo vệ người khuyết tật"),
    ("자동차전용도로", "avtomobillar uchun yo'l", "автомобильная дорога", "đường cho ô tô"),
    ("버스전용차로", "avtobus yo'lagi", "полоса для автобусов", "làn xe buýt"),
    ("중앙분리대", "markaziy ajratuvchi", "разделительная полоса", "dải phân cách"),
    ("횡단보도", "piyodalar o'tish joyi", "пешеходный переход", "vạch sang đường"),
    ("철길건널목", "temir yo'l o'tish joyi", "ж/д переезд", "đường ngang đường sắt"),
    ("교통섬", "yo'l oroli", "островок безопасности", "đảo giao thông"),
    ("졸음쉼터", "dam olish joyi", "зона отдыха", "trạm nghỉ"),
    ("고속도로", "avtomagistral", "автомагистраль", "đường cao tốc"),
    ("일반도로", "oddiy yo'l", "обычная дорога", "đường thường"),
    ("보호구역", "himoya zonasi", "зона защиты", "khu vực bảo vệ"),
    ("중앙선", "markaziy chiziq", "центральная линия", "vạch giữa đường"),
    ("안전지대", "xavfsizlik zonasi", "безопасная зона", "vùng an toàn"),
    ("가속차로", "tezlashtirish yo'lagi", "полоса разгона", "làn tăng tốc"),
    ("감속차로", "sekinlashtirish yo'lagi", "полоса торможения", "làn giảm tốc"),
    ("교차로", "choraha", "перекрёсток", "ngã tư"),
    ("주차장", "parking joyi", "парковка", "bãi đỗ xe"),
    ("정류장", "bekat", "остановка", "trạm dừng"),

    # Driving actions compound
    ("난폭운전", "qo'pol haydash", "агрессивное вождение", "lái xe hung hãn"),
    ("보복운전", "qasos haydash", "мстительное вождение", "lái xe trả thù"),
    ("졸음운전", "uyqusirash holda haydash", "сонное вождение", "lái xe buồn ngủ"),
    ("음주운전", "mast holda haydash", "нетрезвое вождение", "lái xe say rượu"),
    ("경제운전", "tejamkor haydash", "экономичное вождение", "lái xe tiết kiệm"),
    ("안전운전", "xavfsiz haydash", "безопасное вождение", "lái xe an toàn"),
    ("친환경", "ekologik", "экологичное", "thân thiện m.trường"),

    # Compound safety/accident terms
    ("교통사고", "yo'l hodisasi", "ДТП", "tai nạn giao thông"),
    ("혈중알코올농도", "qondagi spirt darajasi", "концентрация алкоголя в крови", "nồng độ cồn trong máu"),
    ("음주측정", "spirtli ichimlik tekshiruvi", "проверка на алкоголь", "đo nồng độ cồn"),
    ("안전거리", "xavfsiz masofa", "безопасная дистанция", "khoảng cách an toàn"),
    ("안전벨트", "xavfsizlik kamari", "ремень безопасности", "dây an toàn"),
    ("사각지대", "ko'r zona", "слепая зона", "điểm mù"),
    ("응급조치", "birinchi yordam", "первая помощь", "sơ cứu"),
    ("구호조치", "qutqarish choralari", "спасательные меры", "cứu hộ"),
    ("책임보험", "majburiy sug'urta", "обяз. страхование", "bảo hiểm bắt buộc"),
    ("적성검사", "yaroqlilik tekshiruvi", "проверка пригодности", "kiểm tra năng lực"),
    ("자동차검사", "avtomobil tekshiruvi", "техосмотр", "kiểm định xe"),
    ("운행기록장치", "yurish yozib olish qurilmasi", "тахограф", "thiết bị ghi hành trình"),
    ("운행기록", "yurish yozuvi", "запись движения", "ghi hành trình"),
    ("운전경력", "haydovchilik tajribasi", "водительский стаж", "kinh nghiệm lái xe"),
    ("운전행동", "haydash harakati", "действия водителя", "hành vi lái xe"),
    ("블랙박스", "qora quti", "видеорегистратор", "camera hành trình"),

    # Traffic signals compound
    ("녹색 화살표 신호", "yashil o'q signali", "сигнал зелёной стрелки", "đèn mũi tên xanh"),
    ("녹색 화살표", "yashil o'q", "зелёная стрелка", "mũi tên xanh"),
    ("적색 점멸", "qizil miltillash", "красное мигание", "đỏ nhấp nháy"),
    ("황색 점멸", "sariq miltillash", "жёлтое мигание", "vàng nhấp nháy"),
    ("비상점멸등", "favqulodda signal", "аварийная сигнализация", "đèn khẩn cấp"),
    ("방향지시등", "yo'nalish ko'rsatkich", "указатель поворота", "đèn xi nhan"),
    ("주정차금지", "to'xtash va parking taqiq", "запрет остановки и стоянки", "cấm dừng đỗ"),
    ("진입금지", "kirish taqiq", "въезд запрещён", "cấm đi vào"),
    ("통행금지", "o'tish taqiq", "проезд запрещён", "cấm lưu thông"),
    ("차로변경", "yo'lakni almashtirish", "смена полосы", "đổi làn"),

    # Driving test types
    ("학과시험", "nazariy imtihon", "теоретический экзамен", "thi lý thuyết"),
    ("기능시험", "amaliy imtihon", "практический экзамен", "thi thực hành"),
    ("도로주행시험", "yo'lda haydash imtihoni", "экзамен по вождению", "thi lái xe trên đường"),

    # Penalty compound
    ("면허취소", "guvohnomani bekor qilish", "лишение прав", "thu hồi bằng"),
    ("면허정지", "guvohnomani to'xtatish", "приостановка прав", "đình chỉ bằng"),

    # Measurement compound
    ("승차정원", "yo'lovchilar sig'imi", "вместимость", "sức chứa"),
    ("적재중량", "yuk og'irligi", "грузоподъёмность", "tải trọng"),
    ("차량총중량", "transport og'irligi", "полная масса ТС", "tổng trọng lượng xe"),
    ("배기량", "dvigatel hajmi", "объём двигателя", "dung tích động cơ"),
    ("유효기간", "amal qilish muddati", "срок действия", "thời hạn hiệu lực"),
    ("총중량", "umumiy og'irlik", "общий вес", "tổng trọng lượng"),

    # Authority
    ("시·도 경찰청장", "viloyat politsiya boshlig'i", "нач. полиции провинции", "Giám đốc CA tỉnh"),
    ("경찰공무원", "politsiya xodimi", "полицейский", "cảnh sát"),
    ("교통경찰", "yo'l politsiyasi", "дорожная полиция", "CSGT"),
    ("경찰청장", "bosh politsiya", "глав. нач. полиции", "Tổng GĐ Cảnh sát"),
    ("경찰서장", "politsiya boshlig'i", "начальник полиции", "trưởng công an"),
    ("초보운전자", "yangi haydovchi", "начинающий водитель", "tài xế mới"),
    ("운송사업자", "transport kompaniyasi", "транспортная компания", "công ty vận tải"),

    # Vehicle parts
    ("배기가스", "egzoz gazi", "выхлопные газы", "khí thải"),
    ("사이드미러", "yon oyna", "боковое зеркало", "gương bên"),
    ("백미러", "orqa oyna", "зеркало зад. вида", "gương hậu"),
    ("안개등", "tuman chiroqlari", "противотум. фары", "đèn sương mù"),
    ("차폭등", "gabarit chiroqlari", "габаритные огни", "đèn kích thước"),
]

# ============================================================
# SINGLE WORDS (matched after compounds)
# ============================================================
SINGLES = {
    # Nouns
    "자동차": ("avtomobil", "автомобиль", "ô tô"),
    "자전거": ("velosiped", "велосипед", "xe đạp"),
    "도로": ("yo'l", "дорога", "đường"),
    "차로": ("harakat yo'lagi", "полоса движения", "làn đường"),
    "차선": ("harakat chizig'i", "полоса", "vạch kẻ đường"),
    "갓길": ("yo'l chekkasi", "обочина", "lề đường"),
    "터널": ("tunnel", "тоннель", "hầm"),
    "다리": ("ko'prik", "мост", "cầu"),
    "노면": ("yo'l yuzasi", "дорожное покрытие", "mặt đường"),
    "운전": ("haydash", "вождение", "lái xe"),
    "운행": ("harakatlanish", "движение", "vận hành"),
    "주행": ("yurish", "езда", "di chuyển"),
    "속도": ("tezlik", "скорость", "tốc độ"),
    "신호": ("signal", "сигнал", "tín hiệu"),
    "신호등": ("svetofor", "светофор", "đèn tín hiệu"),
    "앞지르기": ("o'zib o'tish", "обгон", "vượt xe"),
    "끼어들기": ("oraliqqa kirish", "вклинивание", "chen lấn"),
    "추월": ("o'zib o'tish", "обгон", "vượt xe"),
    "좌회전": ("chapga burilish", "поворот налево", "rẽ trái"),
    "우회전": ("o'ngga burilish", "поворот направо", "rẽ phải"),
    "유턴": ("U-burilish", "разворот", "quay đầu xe"),
    "직진": ("to'g'ri yurish", "прямо", "đi thẳng"),
    "후진": ("orqaga yurish", "задний ход", "lùi xe"),
    "서행": ("sekin harakat", "медленная езда", "đi chậm"),
    "정지": ("to'xtash", "остановка", "dừng lại"),
    "정차": ("qisqa to'xtash", "кратк. остановка", "dừng xe"),
    "주차": ("parking", "парковка", "đỗ xe"),
    "주정차": ("to'xtash va parking", "остановка и стоянка", "dừng đỗ"),
    "양보": ("yo'l berish", "уступить дорогу", "nhường đường"),
    "견인": ("tirkash", "буксировка", "kéo xe"),
    "감속": ("sekinlashish", "замедление", "giảm tốc"),
    "가속": ("tezlashish", "ускорение", "tăng tốc"),
    "회전": ("burilish", "поворот", "rẽ"),
    "진입": ("kirish", "въезд", "đi vào"),
    "통행": ("o'tish", "проезд", "lưu thông"),
    "금지": ("taqiq", "запрет", "cấm"),
    "허용": ("ruxsat", "разрешение", "cho phép"),
    "위반": ("qoidabuzarlik", "нарушение", "vi phạm"),
    "단속": ("nazorat", "контроль", "kiểm tra"),
    "처벌": ("jazo", "наказание", "xử phạt"),
    "처분": ("qaror", "решение", "quyết định"),
    "벌점": ("jarima balli", "штрафные баллы", "điểm phạt"),
    "벌금": ("jarima", "штраф", "tiền phạt"),
    "과태료": ("ma'muriy jarima", "админ. штраф", "phạt hành chính"),
    "범칙금": ("jarima puli", "штраф", "tiền phạt"),
    "면허": ("guvohnoma", "права", "bằng lái"),
    "운전자": ("haydovchi", "водитель", "người lái xe"),
    "보행자": ("piyoda", "пешеход", "người đi bộ"),
    "어린이": ("bolalar", "дети", "trẻ em"),
    "노인": ("keksalar", "пожилые", "người già"),
    "장애인": ("nogironlar", "инвалиды", "người khuyết tật"),
    "경찰관": ("politsiya", "полицейский", "cảnh sát"),
    "승객": ("yo'lovchi", "пассажир", "hành khách"),
    "동승자": ("yo'lovchi", "пассажир", "hành khách"),
    "탑승자": ("yo'lovchi", "пассажир", "người trên xe"),
    "피해자": ("jabrlanuvchi", "потерпевший", "nạn nhân"),
    "가해자": ("aybdor", "виновник", "thủ phạm"),
    "목격자": ("guvoh", "свидетель", "nhân chứng"),
    "교차로": ("choraha", "перекрёсток", "ngã tư"),
    "횡단보도": ("piyodalar o'tish joyi", "пеш. переход", "vạch sang đường"),
    "안전": ("xavfsizlik", "безопасность", "an toàn"),
    "위험": ("xavf", "опасность", "nguy hiểm"),
    "사고": ("hodisa", "авария", "tai nạn"),
    "충돌": ("to'qnashish", "столкновение", "va chạm"),
    "추돌": ("orqadan urilish", "наезд сзади", "đâm đuôi"),
    "전복": ("ag'darilish", "опрокидывание", "lật xe"),
    "부상": ("jarohat", "травма", "thương tích"),
    "사망": ("o'lim", "смерть", "tử vong"),
    "음주": ("ichimlik", "алкоголь", "rượu"),
    "약물": ("dori", "лекарства", "thuốc"),
    "마약": ("giyohvand", "наркотики", "ma túy"),
    "보험": ("sug'urta", "страховка", "bảo hiểm"),
    "에어백": ("havo yostig'i", "подушка безоп.", "túi khí"),
    "화재": ("yong'in", "пожар", "cháy"),
    "브레이크": ("tormoz", "тормоз", "phanh"),
    "핸들": ("rul", "руль", "vô lăng"),
    "타이어": ("shina", "шина", "lốp xe"),
    "엔진": ("dvigatel", "двигатель", "động cơ"),
    "경적": ("signal", "клаксон", "còi"),
    "전조등": ("old fara", "фара", "đèn pha"),
    "미등": ("orqa chiroq", "задний фонарь", "đèn hậu"),
    "비상등": ("favqulodda chiroq", "аварийка", "đèn khẩn cấp"),
    "와이퍼": ("oyna tozalagich", "дворники", "cần gạt nước"),
    "클러치": ("mufta", "сцепление", "ly hợp"),
    "기어": ("uzatma", "передача", "số xe"),
    "안개": ("tuman", "туман", "sương mù"),
    "폭우": ("kuchli yomg'ir", "ливень", "mưa lớn"),
    "폭설": ("kuchli qor", "снегопад", "tuyết lớn"),
    "결빙": ("muzlash", "обледенение", "đóng băng"),
    "야간": ("tun", "ночь", "ban đêm"),
    "주간": ("kunduz", "день", "ban ngày"),
    "택시": ("taksi", "такси", "taxi"),
    "버스": ("avtobus", "автобус", "xe buýt"),
    "트럭": ("yuk mashinasi", "грузовик", "xe tải"),
    "승용차": ("yengil mashina", "легковая машина", "xe con"),
    "차량": ("transport vositasi", "транспорт", "xe cộ"),
    "학교": ("maktab", "школа", "trường học"),
    "유치원": ("bolalar bog'chasi", "детский сад", "mẫu giáo"),
    "병원": ("kasalxona", "больница", "bệnh viện"),
    "경찰서": ("politsiya bo'limi", "полицейский участок", "công an"),
    "소방서": ("o't o'chirish", "пожарная", "cứu hỏa"),
    "구급차": ("tez yordam", "скорая помощь", "cứu thương"),
    "소방차": ("o't o'chirish mashinasi", "пожарная машина", "xe cứu hỏa"),
    "교통": ("yo'l harakati", "дорожное движение", "giao thông"),
    "시험": ("imtihon", "экзамен", "thi"),
    "발급": ("berish", "выдача", "cấp"),
    "신청": ("ariza", "заявление", "đăng ký"),
    "취득": ("olish", "получение", "đạt được"),
    "응시": ("topshirish", "сдача", "dự thi"),
    "갱신": ("yangilash", "обновление", "gia hạn"),
    "등록": ("ro'yxat", "регистрация", "đăng ký"),
    "교육": ("ta'lim", "обучение", "đào tạo"),
    "보행": ("piyoda yurish", "пешее движение", "đi bộ"),
    "인도": ("trotuvar", "тротуар", "vỉa hè"),
    "보도": ("trotuvar", "тротуар", "vỉa hè"),
    "편도": ("bir tomonlama", "одностороннее", "một chiều"),
    "왕복": ("ikki tomonlama", "двустороннее", "hai chiều"),
    "본선": ("asosiy yo'l", "основная дорога", "đường chính"),
    "실선": ("uzluksiz chiziq", "сплошная линия", "vạch liền"),
    "점선": ("uzukli chiziq", "прерывистая линия", "vạch đứt"),
    "이중선": ("qo'sh chiziq", "двойная линия", "vạch đôi"),
    "적색": ("qizil", "красный", "đỏ"),
    "녹색": ("yashil", "зелёный", "xanh"),
    "황색": ("sariq", "жёлтый", "vàng"),
    "백색": ("oq", "белый", "trắng"),
    "점멸": ("miltillash", "мигание", "nhấp nháy"),
    "표지판": ("belgi", "знак", "biển báo"),
    "노면표시": ("yo'l belgilari", "дорожная разметка", "vạch đường"),
    "경찰차": ("politsiya mashinasi", "полицейская машина", "xe cảnh sát"),
    "긴급": ("favqulodda", "экстренный", "khẩn cấp"),
    "신고": ("xabar berish", "сообщение", "báo tin"),
    "구조": ("qutqarish", "спасение", "cứu hộ"),
    "홈페이지": ("veb-sayt", "веб-сайт", "trang web"),
    "영상": ("video", "видео", "video"),
    "참조": ("qarang", "см.", "tham khảo"),
    "사진": ("rasm", "фото", "ảnh"),
    "제한속도": ("tezlik chegarasi", "ограничение скорости", "giới hạn tốc độ"),
    "최고속도": ("maks. tezlik", "макс. скорость", "tốc độ tối đa"),
    "최저속도": ("min. tezlik", "мин. скорость", "tốc độ tối thiểu"),
    "급정지": ("keskin to'xtash", "резкое торможение", "phanh gấp"),
    "급출발": ("keskin jo'nash", "резкий старт", "khởi hành đột ngột"),
    "급가속": ("keskin tezlashish", "резкое ускорение", "tăng tốc đột ngột"),
    "급제동": ("keskin tormozlash", "резкое торможение", "phanh đột ngột"),
    "급핸들": ("keskin rul burish", "резкий поворот руля", "đánh lái gấp"),
    "급커브": ("keskin burilish", "резкий поворот", "cua gấp"),
    "교통표지": ("yo'l belgisi", "дорожный знак", "biển báo"),
    "규제표지": ("taqiqlovchi belgi", "запрещающий знак", "biển cấm"),
    "지시표지": ("ko'rsatuvchi belgi", "указательный знак", "biển chỉ dẫn"),
    "주의표지": ("ogohlantiruvchi belgi", "предупреждающий знак", "biển cảnh báo"),
    "보조표지": ("qo'shimcha belgi", "доп. знак", "biển phụ"),
    "안전표지": ("xavfsizlik belgisi", "знак безопасности", "biển an toàn"),
    "수신호": ("qo'l ishorasi", "ручной сигнал", "tín hiệu tay"),
    "노면전차": ("tramvay", "трамвай", "xe điện"),
    "건설기계": ("qurilish texnikasi", "строительная техника", "máy xây dựng"),
    "관성": ("inersiya", "инерция", "quán tính"),
    "중상": ("og'ir jarohat", "тяжёлая травма", "thương nặng"),
    "경상": ("yengil jarohat", "лёгкая травма", "thương nhẹ"),

    # Common nouns
    "경우": ("holat", "случай", "trường hợp"),
    "기준": ("mezon", "стандарт", "tiêu chuẩn"),
    "종류": ("turi", "вид", "loại"),
    "대상": ("ob'ekt", "объект", "đối tượng"),
    "행위": ("harakat", "действие", "hành vi"),
    "조건": ("shart", "условие", "điều kiện"),
    "방법": ("usul", "способ", "phương pháp"),
    "구간": ("qism", "участок", "đoạn"),
    "지역": ("hudud", "территория", "khu vực"),
    "장소": ("joy", "место", "nơi"),
    "의무": ("majburiyat", "обязанность", "nghĩa vụ"),
    "상황": ("vaziyat", "ситуация", "tình huống"),
    "행동": ("xatti-harakat", "поведение", "hành động"),
    "설명": ("tushuntirish", "объяснение", "giải thích"),
    "사항": ("masala", "пункт", "vấn đề"),
    "목적": ("maqsad", "цель", "mục đích"),
    "원인": ("sabab", "причина", "nguyên nhân"),
    "결과": ("natija", "результат", "kết quả"),
    "조치": ("chora", "мера", "biện pháp"),
    "절차": ("tartib", "процедура", "thủ tục"),
    "규정": ("qoida", "правило", "quy định"),
    "효력": ("kuchi", "действие/сила", "hiệu lực"),
    "사람": ("kishi", "человек", "người"),
    "기간": ("muddat", "срок", "thời hạn"),
    "연습": ("mashq", "практика", "luyện tập"),
    "제외": ("bundan tashqari", "за исключением", "ngoại trừ"),
    "기록": ("yozuv", "запись", "ghi chép"),
    "장치": ("qurilma", "устройство", "thiết bị"),
    "이동": ("harakatlanish", "перемещение", "di chuyển"),
    "반복": ("takrorlash", "повторение", "lặp lại"),
    "위협": ("tahdid", "угроза", "đe dọa"),
    "고장": ("buzilish", "поломка", "hỏng"),
    "제동": ("tormozlash", "торможение", "phanh"),

    # Common adjectives/adverbs
    "킬로미터": ("km", "км", "km"),
    "미터": ("metr", "метров", "mét"),
    "시속": ("soatiga", "км/ч", "km/h"),
    "밤": ("tunda", "ночью", "ban đêm"),
    "낮": ("kunduz", "днём", "ban ngày"),
    "우측": ("o'ng tomon", "правая сторона", "bên phải"),
    "좌측": ("chap tomon", "левая сторона", "bên trái"),
    "전방": ("old tomon", "впереди", "phía trước"),
    "후방": ("orqa tomon", "сзади", "phía sau"),
    "반드시": ("albatta", "обязательно", "nhất định"),
    "모든": ("barcha", "все", "tất cả"),
    "다른": ("boshqa", "другой", "khác"),
    "가장": ("eng", "самый", "nhất"),
    "매시": ("soatiga", "в час", "mỗi giờ"),
    "올바른": ("to'g'ri", "правильное", "đúng đắn"),
    "틀린": ("noto'g'ri", "неправильный", "sai"),
    "맞는": ("to'g'ri", "правильный", "đúng"),
    "다음": ("quyidagi", "следующее", "sau đây"),
    "개월": ("oy", "месяцев", "tháng"),
    "년": ("yil", "лет", "năm"),
    "원": ("von", "вон", "won"),
    "만원": ("man von", "10тыс. вон", "vạn won"),
    "횡단": ("o'tish", "переход", "sang đường"),
    "설치": ("o'rnatish", "установка", "lắp đặt"),
    "확인": ("tekshirish", "проверка", "xác nhận"),
    "신속히": ("tezda", "быстро", "nhanh chóng"),
    "즉시": ("darhol", "немедленно", "ngay lập tức"),
    "가능": ("mumkin", "возможно", "có thể"),
    "불가능": ("imkonsiz", "невозможно", "không thể"),
    "필요": ("zarur", "необходимо", "cần thiết"),
    "중요": ("muhim", "важно", "quan trọng"),
    "적절": ("mos", "подходящий", "phù hợp"),
    "올바른": ("to'g'ri", "правильный", "đúng"),
    "정확": ("aniq", "точный", "chính xác"),
    "시": ("shahar", "город", "thành phố"),
    "도": ("viloyat", "провинция", "tỉnh"),
    "종": ("toifa", "категория", "loại"),
    "제": ("raqam", "номер", "số"),
    "형": ("tur", "тип", "loại"),
    "인승": ("kishilik", "мест", "chỗ ngồi"),
    "세": ("yosh", "лет", "tuổi"),
    "이상": ("va undan ko'p", "и более", "trở lên"),
    "이하": ("va undan kam", "и менее", "trở xuống"),
    "미만": ("kam", "менее", "dưới"),
    "초과": ("ortiq", "свыше", "vượt quá"),
    "이내": ("ichida", "в пределах", "trong vòng"),
    "기타": ("boshqalar", "прочее", "khác"),
    "또는": ("yoki", "или", "hoặc"),
    "및": ("va", "и", "và"),
    "등": ("va b.", "и др.", "v.v."),
    "때": ("payt", "время", "lúc"),
    "후": ("keyin", "после", "sau"),
    "전": ("oldin", "до/перед", "trước"),
    "내": ("ichida", "в пределах", "trong"),
    "간": ("orasida", "между", "giữa"),
    "중": ("davomida/orasida", "в процессе/среди", "trong"),
    "수": ("imkoniyat", "возможность", "khả năng"),
    "곳": ("joy", "место", "nơi"),
    "바퀴": ("g'ildirak", "колесо", "bánh xe"),
    "거리": ("masofa", "расстояние", "khoảng cách"),
    "폭": ("kenglik", "ширина", "chiều rộng"),
    "높이": ("balandlik", "высота", "chiều cao"),
    "탑승": ("minish", "посадка", "lên xe"),
    "하차": ("tushish", "высадка", "xuống xe"),
    "보관": ("saqlash", "хранение", "bảo quản"),
    "운반": ("tashish", "перевозка", "vận chuyển"),
    "적재": ("yuklash", "погрузка", "chất hàng"),
    "하중": ("yuk", "нагрузка", "tải trọng"),
    "무게": ("og'irlik", "вес", "trọng lượng"),
    "길이": ("uzunlik", "длина", "chiều dài"),
    "이용": ("foydalanish", "использование", "sử dụng"),
    "사용": ("ishlatish", "использование", "sử dụng"),
    "관련": ("tegishli", "связанный", "liên quan"),
    "보관": ("saqlash", "хранение", "bảo quản"),
    "구분": ("ajratish", "различие", "phân biệt"),
    "표시": ("belgi", "обозначение", "hiển thị"),
}

# ============================================================
# GRAMMAR PATTERNS - Korean particles → target language
# These are removed or replaced with spaces
# ============================================================
GRAMMAR_REMOVE = [
    # Complex particles (order matters, longest first)
    "에서의", "에서는", "에서도", "에서만", "에서부터",
    "으로서", "으로는", "으로도", "으로의", "으로부터",
    "이라고", "이라는", "이라면", "이라도",
    "에게는", "에게서", "에게도",
    "하여야", "하여도", "하여서",
    "이면서", "으면서",
    "해야만", "하게끔",
    "로서는", "로서의",
    "에게", "에서", "으로", "에는",
    "에도", "에의",
    "이며", "이고", "이나", "이라",
    "하며", "하고", "하는", "하게", "하면", "하여", "해야",
    "받게", "받을", "받은", "받는",
    "할지", "할때",
    "까지", "부터", "만큼", "대한", "따른", "따라", "통해", "위해", "관한", "위하여",
    "있는", "없는", "있을", "없을", "있다", "없다",
    "된다", "한다", "하다",
    "않은", "않는", "않다", "않는다",
    "못한", "못하는",
    "동안",
    "에", "을", "를", "은", "는", "이", "가",
    "의", "와", "과", "도", "로", "며", "라",
    "만", "씩", "별",
]


def translate_text(korean_text, lang_index):
    """Full translation pipeline."""
    result = korean_text

    # Step 1: Replace compound terms (longest first - they're already sorted)
    for item in COMPOUNDS:
        ko_term = item[0]
        translation = item[lang_index + 1]
        if ko_term in result:
            result = result.replace(ko_term, translation)

    # Step 2: Replace single words
    # Sort by length descending to avoid partial matches
    sorted_singles = sorted(SINGLES.items(), key=lambda x: len(x[0]), reverse=True)
    for ko_word, translations in sorted_singles:
        if ko_word in result:
            result = result.replace(ko_word, translations[lang_index])

    # Step 3: Remove Korean grammar particles
    for particle in GRAMMAR_REMOVE:
        result = result.replace(particle, " ")

    # Step 4: Remove remaining isolated Korean characters
    result = re.sub(r'[가-힣ㄱ-ㅎㅏ-ㅣ]+', '', result)

    # Step 5: Clean up
    result = re.sub(r'\s+', ' ', result).strip()
    result = re.sub(r'\s+([?.,!:;)])', r'\1', result)
    result = re.sub(r'([(\[])\s+', r'\1', result)
    result = re.sub(r'\(\s*\)', '', result)  # Remove empty parens
    result = re.sub(r'\s+', ' ', result).strip()

    # If result is empty or too short, return original Korean
    if len(result.strip()) < 3:
        return korean_text

    return result


def main():
    # Reload original data
    with open('assets/questions.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    translated_count = 0
    k_questions = [q for q in data['questions'] if q['id'].startswith('K')]

    for q in k_questions:
        ko_text = q['questionText']['ko']
        q['questionText']['uz'] = translate_text(ko_text, 0)
        q['questionText']['ru'] = translate_text(ko_text, 1)
        q['questionText']['vi'] = translate_text(ko_text, 2)

        for ans in q['answers']:
            ko_ans = ans['answerText']['ko']
            ans['answerText']['uz'] = translate_text(ko_ans, 0)
            ans['answerText']['ru'] = translate_text(ko_ans, 1)
            ans['answerText']['vi'] = translate_text(ko_ans, 2)

        if 'explanation' in q and q['explanation'].get('ko'):
            ko_exp = q['explanation']['ko']
            q['explanation']['uz'] = translate_text(ko_exp, 0)
            q['explanation']['ru'] = translate_text(ko_exp, 1)
            q['explanation']['vi'] = translate_text(ko_exp, 2)

        translated_count += 1

    with open('assets/questions.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"Translated {translated_count} Korean questions")

    # Show diverse samples
    for q_id in ['K001', 'K005', 'K010', 'K050', 'K100', 'K200', 'K300', 'K400', 'K500']:
        for q in data['questions']:
            if q['id'] == q_id:
                print(f"\n=== {q['id']} ===")
                print(f"ko: {q['questionText']['ko']}")
                print(f"uz: {q['questionText']['uz']}")
                print(f"ru: {q['questionText']['ru']}")
                if q['answers']:
                    a = q['answers'][0]
                    print(f"  A-ko: {a['answerText']['ko']}")
                    print(f"  A-uz: {a['answerText']['uz']}")
                    print(f"  A-ru: {a['answerText']['ru']}")
                break

    # Coverage stats
    total_chars = 0
    korean_chars = 0
    for q in k_questions:
        for lang in ['uz', 'ru', 'vi']:
            text = q['questionText'][lang]
            for ch in text:
                total_chars += 1
                if '\uAC00' <= ch <= '\uD7A3' or '\u3131' <= ch <= '\u318E':
                    korean_chars += 1
            for ans in q['answers']:
                text = ans['answerText'][lang]
                for ch in text:
                    total_chars += 1
                    if '\uAC00' <= ch <= '\uD7A3' or '\u3131' <= ch <= '\u318E':
                        korean_chars += 1

    print(f"\n--- Translation coverage ---")
    print(f"Total chars in uz/ru/vi: {total_chars}")
    print(f"Korean chars remaining: {korean_chars}")
    print(f"Coverage: {(1 - korean_chars/total_chars)*100:.1f}%")


if __name__ == '__main__':
    main()
