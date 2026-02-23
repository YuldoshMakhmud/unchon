import '../../domain/entities/dictionary_word.dart';

abstract class DictionaryLocalDataSource {
  List<DictionaryWord> getAllWords();
}

class DictionaryLocalDataSourceImpl implements DictionaryLocalDataSource {
  @override
  List<DictionaryWord> getAllWords() => _allWords;

  static final List<DictionaryWord> _allWords = [
    // ===== BELGILAR (Signs) =====
    DictionaryWord(ko: '정지', uz: "To'xtash", ru: 'Стоп', vi: 'Dừng lại', category: 'signs', emoji: '🛑', pronunciation: 'jeongji', example: '정지 표지판에서 반드시 멈추세요.'),
    DictionaryWord(ko: '주의', uz: 'Diqqat', ru: 'Внимание', vi: 'Chú ý', category: 'signs', emoji: '⚠️', pronunciation: 'juui'),
    DictionaryWord(ko: '금지', uz: 'Taqiqlangan', ru: 'Запрещено', vi: 'Cấm', category: 'signs', emoji: '🚫', pronunciation: 'geumji'),
    DictionaryWord(ko: '진입금지', uz: 'Kirish taqiqlanadi', ru: 'Въезд запрещён', vi: 'Cấm đi vào', category: 'signs', emoji: '⛔', pronunciation: 'jinip geumji'),
    DictionaryWord(ko: '일방통행', uz: 'Bir tomonlama harakat', ru: 'Одностороннее движение', vi: 'Đường một chiều', category: 'signs', emoji: '➡️', pronunciation: 'ilbang tongheng'),
    DictionaryWord(ko: '유턴금지', uz: 'U-burilish taqiqlanadi', ru: 'Разворот запрещён', vi: 'Cấm quay đầu', category: 'signs', emoji: '🔄', pronunciation: 'yuteon geumji'),
    DictionaryWord(ko: '속도제한', uz: 'Tezlik cheklovi', ru: 'Ограничение скорости', vi: 'Giới hạn tốc độ', category: 'signs', emoji: '🚦', pronunciation: 'sokdo jehan'),
    DictionaryWord(ko: '어린이보호구역', uz: 'Bolalar himoya zonasi', ru: 'Зона защиты детей', vi: 'Khu vực bảo vệ trẻ em', category: 'signs', emoji: '🚸', pronunciation: 'eorini boho guyeok', example: '어린이보호구역에서 30km/h 이하로 주행하세요.'),
    DictionaryWord(ko: '횡단보도', uz: "Piyodalar o'tish joyi", ru: 'Пешеходный переход', vi: 'Vạch qua đường', category: 'signs', emoji: '🚶', pronunciation: 'hoengdan bodo'),
    DictionaryWord(ko: '신호등', uz: 'Svetofor', ru: 'Светофор', vi: 'Đèn giao thông', category: 'signs', emoji: '🚥', pronunciation: 'sinhodeung'),
    DictionaryWord(ko: '보행자전용', uz: 'Faqat piyodalar uchun', ru: 'Только для пешеходов', vi: 'Chỉ dành cho người đi bộ', category: 'signs', emoji: '🚷', pronunciation: 'bohaengja jeonyong'),
    DictionaryWord(ko: '주차금지', uz: 'Parking taqiqlanadi', ru: 'Парковка запрещена', vi: 'Cấm đỗ xe', category: 'signs', emoji: '🅿️', pronunciation: 'jucha geumji'),

    // ===== QOIDALAR (Rules) =====
    DictionaryWord(ko: '운전면허', uz: 'Haydovchilik guvohnomasi', ru: 'Водительское удостоверение', vi: 'Giấy phép lái xe', category: 'rules', emoji: '📋', pronunciation: 'unjeon myeonheo', example: '운전면허를 취득하려면 시험에 합격해야 합니다.'),
    DictionaryWord(ko: '교통법규', uz: "Yo'l harakati qoidalari", ru: 'Правила дорожного движения', vi: 'Luật giao thông', category: 'rules', emoji: '📜', pronunciation: 'gyotong beopgyu'),
    DictionaryWord(ko: '음주운전', uz: 'Mast holda haydash', ru: 'Вождение в нетрезвом виде', vi: 'Lái xe say rượu', category: 'rules', emoji: '🍺', pronunciation: 'eumju unjeon', example: '음주운전은 절대 하지 마세요.'),
    DictionaryWord(ko: '벌금', uz: 'Jarima', ru: 'Штраф', vi: 'Tiền phạt', category: 'rules', emoji: '💰', pronunciation: 'beolgeum'),
    DictionaryWord(ko: '면허취소', uz: 'Guvohnoma bekor qilish', ru: 'Лишение прав', vi: 'Thu hồi bằng lái', category: 'rules', emoji: '❌', pronunciation: 'myeonheo chwiso'),
    DictionaryWord(ko: '면허정지', uz: "Guvohnomani to'xtatish", ru: 'Приостановка прав', vi: 'Tạm đình chỉ bằng lái', category: 'rules', emoji: '⏸️', pronunciation: 'myeonheo jeongji'),
    DictionaryWord(ko: '보험', uz: "Sug'urta", ru: 'Страховка', vi: 'Bảo hiểm', category: 'rules', emoji: '🛡️', pronunciation: 'boheom'),
    DictionaryWord(ko: '안전벨트', uz: 'Xavfsizlik kamari', ru: 'Ремень безопасности', vi: 'Dây an toàn', category: 'rules', emoji: '🔒', pronunciation: 'anjeon belteu', example: '안전벨트는 항상 착용해야 합니다.'),
    DictionaryWord(ko: '양보', uz: "Yo'l berish", ru: 'Уступить дорогу', vi: 'Nhường đường', category: 'rules', emoji: '🤝', pronunciation: 'yangbo'),
    DictionaryWord(ko: '우선순위', uz: 'Ustunlik', ru: 'Приоритет', vi: 'Quyền ưu tiên', category: 'rules', emoji: '🥇', pronunciation: 'useon sunwi'),
    DictionaryWord(ko: '과속', uz: 'Tezlikdan oshish', ru: 'Превышение скорости', vi: 'Chạy quá tốc độ', category: 'rules', emoji: '⚡', pronunciation: 'gwasok'),
    DictionaryWord(ko: '신호위반', uz: 'Svetoforni buzish', ru: 'Проезд на красный', vi: 'Vượt đèn đỏ', category: 'rules', emoji: '🔴', pronunciation: 'sinho wiban'),

    // ===== TRANSPORT (Vehicle) =====
    DictionaryWord(ko: '승용차', uz: 'Yengil avtomobil', ru: 'Легковой автомобиль', vi: 'Xe ô tô con', category: 'vehicle', emoji: '🚗', pronunciation: 'seungyongcha'),
    DictionaryWord(ko: '화물차', uz: 'Yuk mashinasi', ru: 'Грузовик', vi: 'Xe tải', category: 'vehicle', emoji: '🚛', pronunciation: 'hwamulcha'),
    DictionaryWord(ko: '버스', uz: 'Avtobus', ru: 'Автобус', vi: 'Xe buýt', category: 'vehicle', emoji: '🚌', pronunciation: 'beoseu'),
    DictionaryWord(ko: '오토바이', uz: 'Mototsikl', ru: 'Мотоцикл', vi: 'Xe máy', category: 'vehicle', emoji: '🏍️', pronunciation: 'otobai'),
    DictionaryWord(ko: '자전거', uz: 'Velosiped', ru: 'Велосипед', vi: 'Xe đạp', category: 'vehicle', emoji: '🚲', pronunciation: 'jajeongeo'),
    DictionaryWord(ko: '택시', uz: 'Taksi', ru: 'Такси', vi: 'Taxi', category: 'vehicle', emoji: '🚕', pronunciation: 'taeksi'),
    DictionaryWord(ko: '구급차', uz: 'Tez yordam mashinasi', ru: 'Скорая помощь', vi: 'Xe cứu thương', category: 'vehicle', emoji: '🚑', pronunciation: 'gugeupcha'),
    DictionaryWord(ko: '소방차', uz: "O't o'chirish mashinasi", ru: 'Пожарная машина', vi: 'Xe cứu hỏa', category: 'vehicle', emoji: '🚒', pronunciation: 'sobangcha'),
    DictionaryWord(ko: '경찰차', uz: 'Politsiya mashinasi', ru: 'Полицейская машина', vi: 'Xe cảnh sát', category: 'vehicle', emoji: '🚔', pronunciation: 'gyeongchalcha'),
    DictionaryWord(ko: '견인차', uz: 'Tortuvchi mashina', ru: 'Эвакуатор', vi: 'Xe kéo', category: 'vehicle', emoji: '🚜', pronunciation: 'gyeonincha'),

    // ===== YO'L (Road) =====
    DictionaryWord(ko: '고속도로', uz: 'Avtomagistral', ru: 'Автомагистраль', vi: 'Đường cao tốc', category: 'road', emoji: '🛣️', pronunciation: 'gosok doro'),
    DictionaryWord(ko: '교차로', uz: 'Choraha', ru: 'Перекрёсток', vi: 'Ngã tư', category: 'road', emoji: '🔀', pronunciation: 'gyocharo', example: '교차로에서는 좌우를 잘 살피세요.'),
    DictionaryWord(ko: '차선', uz: 'Harakat qatori', ru: 'Полоса движения', vi: 'Làn đường', category: 'road', emoji: '↔️', pronunciation: 'chaseon'),
    DictionaryWord(ko: '중앙선', uz: 'Markaziy chiziq', ru: 'Разделительная линия', vi: 'Vạch phân cách', category: 'road', emoji: '📏', pronunciation: 'jungangseon'),
    DictionaryWord(ko: '갓길', uz: "Yo'l chetki qismi", ru: 'Обочина', vi: 'Lề đường', category: 'road', emoji: '🚧', pronunciation: 'gatgil'),
    DictionaryWord(ko: '터널', uz: 'Tunnel', ru: 'Тоннель', vi: 'Đường hầm', category: 'road', emoji: '🕳️', pronunciation: 'teoneol'),
    DictionaryWord(ko: '다리', uz: "Ko'prik", ru: 'Мост', vi: 'Cầu', category: 'road', emoji: '🌉', pronunciation: 'dari'),
    DictionaryWord(ko: '회전교차로', uz: 'Aylanma choraha', ru: 'Круговое движение', vi: 'Vòng xoay', category: 'road', emoji: '🔁', pronunciation: 'hoejeon gyocharo'),
    DictionaryWord(ko: '오르막', uz: 'Yokusha', ru: 'Подъём', vi: 'Dốc lên', category: 'road', emoji: '⬆️', pronunciation: 'oreumak'),
    DictionaryWord(ko: '내리막', uz: 'Pastga nishablik', ru: 'Спуск', vi: 'Dốc xuống', category: 'road', emoji: '⬇️', pronunciation: 'naerimak'),
    DictionaryWord(ko: '커브', uz: 'Burilish', ru: 'Поворот', vi: 'Khúc cua', category: 'road', emoji: '↪️', pronunciation: 'keobeu'),

    // ===== XAVFSIZLIK (Safety) =====
    DictionaryWord(ko: '사고', uz: 'Avariya', ru: 'Авария', vi: 'Tai nạn', category: 'safety', emoji: '💥', pronunciation: 'sago'),
    DictionaryWord(ko: '응급처치', uz: 'Birinchi yordam', ru: 'Первая помощь', vi: 'Sơ cứu', category: 'safety', emoji: '🩹', pronunciation: 'eungeup cheochi'),
    DictionaryWord(ko: '비상등', uz: "Avariya chirog'i", ru: 'Аварийная сигнализация', vi: 'Đèn khẩn cấp', category: 'safety', emoji: '🚨', pronunciation: 'bisangdeung'),
    DictionaryWord(ko: '안전거리', uz: 'Xavfsiz masofa', ru: 'Безопасная дистанция', vi: 'Khoảng cách an toàn', category: 'safety', emoji: '📐', pronunciation: 'anjeon geori', example: '앞 차와 안전거리를 유지하세요.'),
    DictionaryWord(ko: '에어백', uz: "Xavfsizlik yostig'i", ru: 'Подушка безопасности', vi: 'Túi khí', category: 'safety', emoji: '🎈', pronunciation: 'eeobaek'),
    DictionaryWord(ko: '소화기', uz: "O't o'chirish apparati", ru: 'Огнетушитель', vi: 'Bình chữa cháy', category: 'safety', emoji: '🧯', pronunciation: 'sohwagi'),
    DictionaryWord(ko: '삼각대', uz: 'Ogohlantirish uchburchagi', ru: 'Знак аварийной остановки', vi: 'Tam giác cảnh báo', category: 'safety', emoji: '🔺', pronunciation: 'samgakdae'),
    DictionaryWord(ko: '사각지대', uz: "Ko'r zona", ru: 'Слепая зона', vi: 'Điểm mù', category: 'safety', emoji: '👁️', pronunciation: 'sagak jidae'),

    // ===== PARKING =====
    DictionaryWord(ko: '주차장', uz: 'Avtoturargoh', ru: 'Парковка', vi: 'Bãi đỗ xe', category: 'parking', emoji: '🅿️', pronunciation: 'juchajang'),
    DictionaryWord(ko: '주차요금', uz: 'Parking narxi', ru: 'Плата за парковку', vi: 'Phí đỗ xe', category: 'parking', emoji: '💳', pronunciation: 'jucha yogeum'),
    DictionaryWord(ko: '견인', uz: 'Olib ketish', ru: 'Эвакуация', vi: 'Kéo xe', category: 'parking', emoji: '🔗', pronunciation: 'gyeonin'),
    DictionaryWord(ko: '장애인주차', uz: 'Nogironlar parkingsi', ru: 'Парковка для инвалидов', vi: 'Chỗ đỗ xe cho người khuyết tật', category: 'parking', emoji: '♿', pronunciation: 'jangaein jucha'),
    DictionaryWord(ko: '평행주차', uz: 'Parallel parking', ru: 'Параллельная парковка', vi: 'Đỗ xe song song', category: 'parking', emoji: '↕️', pronunciation: 'pyeonghaeng jucha'),
    DictionaryWord(ko: '후진', uz: 'Orqaga yurish', ru: 'Задний ход', vi: 'Lùi xe', category: 'parking', emoji: '🔙', pronunciation: 'hujin'),
  ];
}
