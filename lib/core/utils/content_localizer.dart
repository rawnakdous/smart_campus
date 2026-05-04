class ContentLocalizer {
  const ContentLocalizer._();

  static String tr(String english, String language) {
    if (_isFrench(language)) {
      return _french[english] ?? english;
    }
    if (_isArabic(language)) {
      return _arabic[english] ?? english;
    }
    return english;
  }

  static String announcementTitle(String title, String language) {
    return tr(title, language);
  }

  static String announcementBody(String body, String language) {
    return tr(body, language);
  }

  static String eventTitle(String title, String language) {
    return tr(title, language);
  }

  static String eventDescription(String description, String language) {
    return tr(description, language);
  }

  static String relativeTime(DateTime from, String language) {
    final now = DateTime.now();
    final diff = now.difference(from);

    if (diff.inMinutes < 60) {
      final value = diff.inMinutes <= 0 ? 1 : diff.inMinutes;
      if (_isFrench(language)) {
        return 'il y a $value min';
      }
      if (_isArabic(language)) {
        return 'منذ $value دقيقة';
      }
      return '$value min ago';
    }

    if (diff.inHours < 24) {
      final value = diff.inHours;
      if (_isFrench(language)) {
        return 'il y a $value heure${value > 1 ? 's' : ''}';
      }
      if (_isArabic(language)) {
        return 'منذ $value ساعة';
      }
      return '$value hour${value > 1 ? 's' : ''} ago';
    }

    final value = diff.inDays;
    if (_isFrench(language)) {
      return 'il y a $value jour${value > 1 ? 's' : ''}';
    }
    if (_isArabic(language)) {
      return 'منذ $value يوم';
    }
    return '$value day${value > 1 ? 's' : ''} ago';
  }

  static bool _isFrench(String language) {
    final value = language.toLowerCase();
    return value == 'french' || value == 'fr';
  }

  static bool _isArabic(String language) {
    final value = language.toLowerCase();
    return value == 'arabic' || value == 'ar';
  }

  static const Map<String, String> _french = {
    'Announcements': 'Annonces',
    'All': 'Tous',
    'Academic': 'Académique',
    'General': 'Général',
    'Pinned': 'Épinglé',
    'Offline mode active: showing cached announcements.':
        'Mode hors ligne actif : affichage des annonces en cache.',
    'No connection. Showing cached announcements.':
        'Aucune connexion. Affichage des annonces en cache.',
    'Midterm Exam Schedule': 'Planning des examens de mi-session',
    'The midterm exam schedule is now available. Please check your timetable.':
        'Le planning des examens de mi-session est disponible. Veuillez consulter votre emploi du temps.',
    'Library Hours Update': 'Mise à jour des horaires de la bibliothèque',
    'New extended hours during exam period.':
        "Nouveaux horaires prolongés pendant la période d'examens.",
    'Campus Maintenance': 'Maintenance du campus',
    'Network maintenance on Friday, 4:00 PM-6:00 PM.':
        'Maintenance du réseau vendredi, de 16h00 à 18h00.',
    'Sports Day Registration': "Inscription à la journée sportive",
    'Annual sports day registration closes this week.':
        "Les inscriptions à la journée sportive annuelle se terminent cette semaine.",
    'Scholarship Reminder': 'Rappel de bourse',
    'Submit your scholarship renewal form before Monday.':
        'Soumettez votre formulaire de renouvellement de bourse avant lundi.',
    'Internship Fair Booths': "Stands du salon des stages",
    'Company booth map is now available in the Career Center section.':
        'Le plan des stands est maintenant disponible dans la section Centre de carrière.',
    'Course Registration Window': "Fenêtre d'inscription aux cours",
    'Course add/drop window closes tomorrow at 11:59 PM.':
        "La période d'ajout/suppression des cours se termine demain à 23h59.",
    'Safety Alert Drill': "Exercice d'alerte de sécurité",
    'Emergency response drill starts at 2:00 PM near the main hall.':
        "L'exercice de réponse d'urgence commence à 14h00 près du hall principal.",
    'Events': 'Événements',
    'Upcoming': 'À venir',
    'My Events': 'Mes événements',
    'Offline mode active: showing cached events.':
        'Mode hors ligne actif : affichage des événements en cache.',
    'No connection. Showing cached events.':
        'Aucune connexion. Affichage des événements en cache.',
    'Removed from My Events.': 'Supprimé de Mes événements.',
    'Added to My Events.': 'Ajouté à Mes événements.',
    'Joined': 'Inscrit',
    'Register': "S'inscrire",
    'Event Details': "Détails de l'événement",
    'Event not found.': "Événement introuvable.",
    'Registered': 'Inscrit',
    'Open': 'Ouvert',
    'About': 'À propos',
    'Schedule': 'Programme',
    'Day 1 - Workshops': 'Jour 1 - Ateliers',
    'Day 2 - Competitions': 'Jour 2 - Compétitions',
    'Day 3 - Talks & Closing': 'Jour 3 - Conférences et clôture',
    'Event Notes': "Notes de l'événement",
    'Attach a photo to your event notes.':
        "Ajoutez une photo à vos notes d'événement.",
    'Camera': 'Caméra',
    'Gallery': 'Galerie',
    'Unregister': 'Se désinscrire',
    'Register Now': "S'inscrire maintenant",
    'Tech Festival 2026': 'Festival Tech 2026',
    'Hackathon Challenge': 'Défi Hackathon',
    'Career Fair': "Salon de l'emploi",
    'AI Workshop Series': "Série d'ateliers IA",
    'Campus Innovation Day': "Journée de l'innovation du campus",
    'Robotics Expo': 'Expo Robotique',
    'A flagship technology event with keynote talks, live demos, and student innovation showcases.':
        "Un événement technologique majeur avec conférences, démonstrations en direct et vitrines d'innovations étudiantes.",
    'An intense coding sprint where teams solve real campus and industry challenges.':
        "Un sprint de développement intense où les équipes résolvent des défis réels du campus et de l'industrie.",
    'Meet recruiters, explore internships, and attend career coaching sessions.':
        "Rencontrez des recruteurs, découvrez des stages et participez à des sessions de coaching carrière.",
    'Hands-on AI sessions covering model building, deployment, and ethical AI practices.':
        "Sessions pratiques d'IA couvrant la création de modèles, le déploiement et les pratiques éthiques.",
    'A full-day program celebrating student startups, prototypes, and research projects.':
        "Un programme d'une journée célébrant les startups étudiantes, prototypes et projets de recherche.",
    'Discover robotics projects, autonomous systems, and hardware demonstrations.':
        'Découvrez des projets robotiques, des systèmes autonomes et des démonstrations matérielles.',
    'Main Campus Arena': 'Arène du campus principal',
    'Engineering Building': "Bâtiment d'ingénierie",
    'Student Center': 'Centre étudiant',
    'Innovation Hub': "Pôle d'innovation",
    'Auditorium': 'Auditorium',
    'Library Hall': 'Hall de la bibliothèque',
  };

  static const Map<String, String> _arabic = {
    'Announcements': 'الإعلانات',
    'All': 'الكل',
    'Academic': 'أكاديمي',
    'General': 'عام',
    'Pinned': 'مثبت',
    'Offline mode active: showing cached announcements.':
        'وضع عدم الاتصال مفعل: يتم عرض الإعلانات المحفوظة.',
    'No connection. Showing cached announcements.':
        'لا يوجد اتصال. يتم عرض الإعلانات المحفوظة.',
    'Midterm Exam Schedule': 'جدول امتحانات منتصف الفصل',
    'The midterm exam schedule is now available. Please check your timetable.':
        'أصبح جدول امتحانات منتصف الفصل متاحا الآن. يرجى التحقق من جدولك.',
    'Library Hours Update': 'تحديث ساعات المكتبة',
    'New extended hours during exam period.':
        'تم تمديد ساعات العمل خلال فترة الامتحانات.',
    'Campus Maintenance': 'صيانة الحرم الجامعي',
    'Network maintenance on Friday, 4:00 PM-6:00 PM.':
        'صيانة الشبكة يوم الجمعة من 4:00 مساء إلى 6:00 مساء.',
    'Sports Day Registration': 'التسجيل ليوم الرياضة',
    'Annual sports day registration closes this week.':
        'ينتهي التسجيل في يوم الرياضة السنوي هذا الأسبوع.',
    'Scholarship Reminder': 'تذكير بالمنحة',
    'Submit your scholarship renewal form before Monday.':
        'يرجى إرسال نموذج تجديد المنحة قبل يوم الاثنين.',
    'Internship Fair Booths': 'أجنحة معرض التدريب',
    'Company booth map is now available in the Career Center section.':
        'خريطة أجنحة الشركات متاحة الآن في قسم مركز التوظيف.',
    'Course Registration Window': 'فترة تسجيل المقررات',
    'Course add/drop window closes tomorrow at 11:59 PM.':
        'تنتهي فترة الإضافة والحذف للمقررات غدا الساعة 11:59 مساء.',
    'Safety Alert Drill': 'تدريب تنبيه السلامة',
    'Emergency response drill starts at 2:00 PM near the main hall.':
        'يبدأ تدريب الاستجابة للطوارئ الساعة 2:00 مساء قرب القاعة الرئيسية.',
    'Events': 'الفعاليات',
    'Upcoming': 'القادمة',
    'My Events': 'فعالياتي',
    'Offline mode active: showing cached events.':
        'وضع عدم الاتصال مفعل: يتم عرض الفعاليات المحفوظة.',
    'No connection. Showing cached events.':
        'لا يوجد اتصال. يتم عرض الفعاليات المحفوظة.',
    'Removed from My Events.': 'تمت الإزالة من فعالياتي.',
    'Added to My Events.': 'تمت الإضافة إلى فعالياتي.',
    'Joined': 'مسجل',
    'Register': 'سجل',
    'Event Details': 'تفاصيل الفعالية',
    'Event not found.': 'الفعالية غير موجودة.',
    'Registered': 'مسجل',
    'Open': 'مفتوح',
    'About': 'حول',
    'Schedule': 'الجدول',
    'Day 1 - Workshops': 'اليوم 1 - ورش العمل',
    'Day 2 - Competitions': 'اليوم 2 - المسابقات',
    'Day 3 - Talks & Closing': 'اليوم 3 - المحاضرات والختام',
    'Event Notes': 'ملاحظات الفعالية',
    'Attach a photo to your event notes.':
        'أرفق صورة بملاحظات الفعالية.',
    'Camera': 'الكاميرا',
    'Gallery': 'المعرض',
    'Unregister': 'إلغاء التسجيل',
    'Register Now': 'سجل الآن',
    'Tech Festival 2026': 'مهرجان التقنية 2026',
    'Hackathon Challenge': 'تحدي الهاكاثون',
    'Career Fair': 'معرض التوظيف',
    'AI Workshop Series': 'سلسلة ورش الذكاء الاصطناعي',
    'Campus Innovation Day': 'يوم الابتكار في الحرم',
    'Robotics Expo': 'معرض الروبوتات',
    'A flagship technology event with keynote talks, live demos, and student innovation showcases.':
        'فعالية تقنية رئيسية تضم كلمات افتتاحية وعروضا مباشرة ومشاريع ابتكار طلابية.',
    'An intense coding sprint where teams solve real campus and industry challenges.':
        'سباق برمجي مكثف تعمل فيه الفرق على حل تحديات حقيقية من الحرم والصناعة.',
    'Meet recruiters, explore internships, and attend career coaching sessions.':
        'التق بمسؤولي التوظيف، واستكشف فرص التدريب، واحضر جلسات الإرشاد المهني.',
    'Hands-on AI sessions covering model building, deployment, and ethical AI practices.':
        'جلسات عملية في الذكاء الاصطناعي تشمل بناء النماذج والنشر والممارسات الأخلاقية.',
    'A full-day program celebrating student startups, prototypes, and research projects.':
        'برنامج يوم كامل للاحتفاء بالشركات الناشئة الطلابية والنماذج الأولية والمشاريع البحثية.',
    'Discover robotics projects, autonomous systems, and hardware demonstrations.':
        'اكتشف مشاريع الروبوتات والأنظمة الذاتية وعروض الأجهزة.',
    'Main Campus Arena': 'ساحة الحرم الرئيسية',
    'Engineering Building': 'مبنى الهندسة',
    'Student Center': 'مركز الطلاب',
    'Innovation Hub': 'مركز الابتكار',
    'Auditorium': 'المدرج',
    'Library Hall': 'قاعة المكتبة',
  };
}

