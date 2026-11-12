// Generated from the prototype's data/catalog.js `FAQ`.
import '../../../core/utils/i18n.dart';

class FaqItem {
  const FaqItem(this.question, this.answer);
  final Bilingual question, answer;
}

class FaqCategory {
  const FaqCategory(this.category, this.items);
  final Bilingual category;
  final List<FaqItem> items;
}

const faqData = <FaqCategory>[
  FaqCategory(Bilingual('Booking', 'الحجز'), [
    FaqItem(
      Bilingual('How do I book a service?', 'كيف أحجز خدمة؟'),
      Bilingual(
        'In six short steps: your details, the service (one or more types of it), your property and address, the date and time of day, any extra requirements and photos, then review and confirm. For cleaning you see an estimated price and can accept it or ask for a quotation; Cleany then confirms the exact arrival time. Maintenance, repairs and facility work are priced by quotation.',
        'في ست خطوات قصيرة: بياناتك، ثم الخدمة (نوع واحد منها أو أكثر)، ثم العقار والعنوان، ثم التاريخ والفترة، ثم أي متطلبات إضافية وصور، وأخيرًا المراجعة والتأكيد. وفي التنظيف يظهر لك سعر تقديري يمكنك قبوله أو طلب عرض سعر، ثم تؤكد كليني موعد الوصول بالضبط. أما الصيانة والإصلاحات وإدارة المرافق فتُسعَّر بعرض سعر.',
      ),
    ),
    FaqItem(
      Bilingual('Can I book without an account?', 'هل يمكنني الحجز دون حساب؟'),
      Bilingual(
        'You can look around as a guest. To book, send a request or see your bookings, sign in or create an account, and we take you straight back to what you were doing.',
        'يمكنك التصفح كضيف. وللحجز أو إرسال طلب أو متابعة حجوزاتك، سجّل الدخول أو أنشئ حسابًا، وسنعيدك مباشرة إلى ما كنت تفعله.',
      ),
    ),
    FaqItem(
      Bilingual('How many hours do I need?', 'كم ساعة أحتاج؟'),
      Bilingual(
        'You don\'t need to work it out: the booking form estimates the hours and the team size from your property\'s size, rooms and bathrooms. You can change the hours of each service before you send the request.',
        'لا داعي لحسابها بنفسك: يقدّر نموذج الحجز عدد الساعات وحجم الفريق حسب مساحة العقار وعدد الغرف ودورات المياه، ويمكنك تعديل ساعات كل خدمة قبل إرسال الطلب.',
      ),
    ),
    FaqItem(
      Bilingual('Can I choose my cleaner?', 'هل يمكنني اختيار العاملة؟'),
      Bilingual(
        'Cleany Services are always done by Cleany\'s own trained team. To use a partner company instead, book from that company\'s page. Either way you see who is coming in the app. Requests for a preferred cleaner are planned for a later update.',
        'تُنفَّذ خدمات كليني دائمًا بفريق كليني المدرَّب. وإن أردت شركة شريكة فاحجز من صفحتها. وفي الحالتين تظهر لك في التطبيق بيانات من سيحضر. وطلب عاملة مفضلة مخطط له في تحديث لاحق.',
      ),
    ),
    FaqItem(
      Bilingual(
        'How are companies on Cleany checked?',
        'كيف تتحقق كليني من الشركات؟',
      ),
      Bilingual(
        'Every partner applies through the Cleany website. Cleany reviews the application and documents, signs a partnership contract with the company and checks its profile before it can take bookings. Ratings come only from customers who booked through the app.',
        'تتقدم كل شركة شريكة بطلبها عبر موقع كليني، فتراجع كليني الطلب والمستندات وتوقّع مع الشركة عقد الشراكة وتتحقق من ملفها قبل أن تستقبل الحجوزات. ولا تأتي التقييمات إلا من عملاء حجزوا عبر التطبيق.',
      ),
    ),
    FaqItem(
      Bilingual('How is the Top 10 ranked?', 'كيف تُرتَّب قائمة أفضل 10؟'),
      Bilingual(
        'By customer rating, the number of reviews and the number of completed jobs. A rating from a handful of reviews counts for less than one from hundreds. Companies can\'t pay for a place, and Cleany\'s own team is not included.',
        'حسب تقييم العملاء وعدد التقييمات وعدد المهام المنجزة، ويُحتسب التقييم المبني على عدد قليل من المراجعات بوزن أقل من تقييم مبني على المئات. ولا يمكن لأي شركة أن تدفع مقابل مكانها، ولا يُدرج فريق كليني في القائمة.',
      ),
    ),
  ]),
  FaqCategory(Bilingual('Payments', 'الدفع'), [
    FaqItem(
      Bilingual('How can I pay?', 'كيف يمكنني الدفع؟'),
      Bilingual(
        'Cash to the team when the job is done; card, either to the team (card machine) or by a payment link after the job; or online payment by card in the app.',
        'نقدًا للفريق عند انتهاء العمل، أو بالبطاقة للفريق (جهاز دفع) أو عبر رابط دفع بعد العمل، أو دفعًا إلكترونيًا بالبطاقة في التطبيق.',
      ),
    ),
    FaqItem(
      Bilingual('When is my card charged?', 'متى يُخصم المبلغ من بطاقتي؟'),
      Bilingual(
        'With online payment: when you send a request at the estimated price, or when you accept a quotation. If the booking can\'t go ahead, you get a full refund.',
        'عند اختيار الدفع الإلكتروني: عند إرسال الطلب بالسعر التقديري، أو عند الموافقة على عرض السعر. وإذا تعذّر تنفيذ الحجز، يُعاد إليك المبلغ كاملًا.',
      ),
    ),
    FaqItem(
      Bilingual('How long do refunds take?', 'كم تستغرق إعادة المبالغ؟'),
      Bilingual(
        'Card refunds usually reach your account within 5–10 business days, depending on your bank.',
        'تصل المبالغ المعادة إلى البطاقة عادة خلال 5 إلى 10 أيام عمل حسب البنك.',
      ),
    ),
  ]),
  FaqCategory(Bilingual('Changes and cancellations', 'التعديل والإلغاء'), [
    FaqItem(
      Bilingual(
        'Can I cancel or reschedule?',
        'هل يمكنني الإلغاء أو تغيير الموعد؟',
      ),
      Bilingual(
        'You can reschedule any booking until 24 hours before the start. Bookings for Cleany\'s own cleaning and maintenance services can\'t be cancelled, only rescheduled. For a partner company\'s booking, send a cancellation request from the booking: the company accepts or declines it, and if it is accepted less than 24 hours before the start, a 50% fee applies.',
        'يمكنك تغيير موعد أي حجز حتى 24 ساعة قبل البدء. ولا يمكن إلغاء حجوزات خدمات كليني للتنظيف والصيانة، بل تغيير موعدها فقط. أما حجز الشركة الشريكة فترسل طلب إلغاء من صفحة الحجز، فتقبله الشركة أو ترفضه، وإذا قُبل قبل أقل من 24 ساعة من البدء تُطبق رسوم بنسبة 50%.',
      ),
    ),
    FaqItem(
      Bilingual(
        'What if Cleany has to cancel?',
        'ماذا لو اضطرت كليني إلى الإلغاء؟',
      ),
      Bilingual(
        'We tell you straight away, offer another time and refund anything you\'ve paid if the new time doesn\'t suit you.',
        'نبلغك فورًا ونقترح موعدًا آخر، ونعيد لك ما دفعته إن لم يناسبك الموعد الجديد.',
      ),
    ),
  ]),
  FaqCategory(Bilingual('Our team', 'فريقنا'), [
    FaqItem(
      Bilingual('Who will come to my home?', 'من سيحضر إلى منزلي؟'),
      Bilingual(
        'For Cleany Services, a member of Cleany\'s own trained team. For a partner company\'s booking, a team member from that company. You see who is assigned in the app before your appointment.',
        'في خدمات كليني، أحد أفراد فريق كليني المدرَّب. وفي حجوزات الشركات الشريكة، أحد أفراد فريق تلك الشركة. وتظهر لك بيانات الفريق المكلّف في التطبيق قبل موعدك.',
      ),
    ),
    FaqItem(
      Bilingual(
        'Do I need to provide supplies?',
        'هل عليّ توفير مواد التنظيف؟',
      ),
      Bilingual(
        'In the booking form, choose whether Cleany brings the equipment and the cleaning materials (materials add QAR 10 per worker-hour) or you provide them.',
        'في نموذج الحجز اختر هل تحضر كليني المعدات ومواد التنظيف (تضيف المواد 10 ر.ق لكل ساعة عمل) أم توفرها بنفسك.',
      ),
    ),
  ]),
  FaqCategory(Bilingual('Account', 'الحساب'), [
    FaqItem(
      Bilingual('How do I delete my account?', 'كيف أحذف حسابي؟'),
      Bilingual(
        'Go to Profile, then Delete account. We confirm the request and complete it within 30 days.',
        'من الملف الشخصي اختر حذف الحساب، وسنؤكد الطلب ونكمله خلال 30 يومًا.',
      ),
    ),
  ]),
];
