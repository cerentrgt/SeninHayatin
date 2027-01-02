/// Türkçe metinlerin İngilizce karşılıkları.
const english = <String, String>{
  // Ortak
  'Kaydet': 'Save',
  'Kaydediliyor…': 'Saving…',
  'Sil': 'Delete',
  'Vazgeç': 'Cancel',
  'Başlık': 'Title',
  'Tarih': 'Date',
  'Tarih seç': 'Pick a date',
  'Tarihi kaldır': 'Clear date',
  'Başka bir kelimeyle ara.': 'Try a different word.',
  'Kaydedilemedi. Tekrar dene.': 'Couldn’t save. Try again.',
  'Kaydedilemedi. Yazdıkların burada, tekrar dene.':
      'Couldn’t save. Your text is still here, try again.',
  'Silinemedi. Tekrar dene.': 'Couldn’t delete. Try again.',
  'Sildikten sonra geri alamazsın.': 'You can’t undo this.',
  'Kaydetmeden çıkılsın mı?': 'Leave without saving?',
  'Yazdıkların kaybolur.': 'What you wrote will be lost.',
  'Çık': 'Leave',
  'Yazmaya devam et': 'Keep writing',
  'Kayıtların yüklenemedi': 'Couldn’t load your entries',
  'İnternetini kontrol edip uygulamayı yeniden aç.':
      'Check your internet connection and reopen the app.',
  'Bir şeyler ters gitti. Tekrar dene.': 'Something went wrong. Try again.',

  // Karşılama ve giriş
  'Anılarını sakla, hayallerini takip et, aklındakileri not al.':
      'Keep your memories, follow your dreams, jot down what’s on your mind.',
  'Hesap oluştur': 'Create account',
  'Giriş yap': 'Sign in',
  'Tekrar hoş geldin': 'Welcome back',
  'Kaldığın yerden devam et.': 'Pick up where you left off.',
  'Şifremi unuttum': 'Forgot password',
  'Anıların yalnızca senin hesabında görünür.':
      'Your memories are only visible in your account.',
  'Adın': 'Your name',
  'Adını yaz': 'Enter your name',
  'E-posta': 'Email',
  'E-posta adresini yaz': 'Enter your email address',
  'E-posta adresi geçerli görünmüyor': 'That email address doesn’t look right',
  'E-posta adresi geçerli görünmüyor.':
      'That email address doesn’t look right.',
  'Şifre': 'Password',
  'Şifreni yaz': 'Enter your password',
  'Şifre en az 6 karakter olmalı': 'Use at least 6 characters',
  'En az 6 karakter': 'At least 6 characters',
  'Şifreyi göster': 'Show password',
  'Şifreyi gizle': 'Hide password',
  'Şifreni sıfırla': 'Reset your password',
  'E-postana yeni şifre belirlemen için bir bağlantı gönderelim.':
      'We’ll email you a link to set a new password.',
  'Bağlantı gönder': 'Send link',
  'Bu e-postayla bir hesap varsa bağlantı gönderildi. Spam klasörüne de bak.':
      'If there’s an account with this email, we’ve sent a link. Check your spam folder too.',
  'E-posta veya şifre yanlış.': 'Wrong email or password.',
  'Bu e-posta ile zaten bir hesap var. Giriş yapmayı dene.':
      'There’s already an account with this email. Try signing in.',
  'Bu şifre çok zayıf. En az 6 karakter kullan.':
      'This password is too weak. Use at least 6 characters.',
  'Bu hesap kapatılmış.': 'This account has been disabled.',
  'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.':
      'Too many attempts. Wait a little and try again.',
  'İnternete bağlanılamadı. Bağlantını kontrol et.':
      'Couldn’t connect to the internet. Check your connection.',
  'Bu e-posta başka bir giriş yöntemiyle kayıtlı.':
      'This email is registered with a different sign-in method.',

  // Bugün
  'Bugün': 'Today',
  'Günaydın': 'Good morning',
  'İyi günler': 'Good afternoon',
  'İyi akşamlar': 'Good evening',
  'İyi geceler': 'Good night',
  'Bugün nasıldı?': 'How was today?',
  'Bugünün anısı': 'Today’s memory',
  'Son yedi gün': 'Last seven days',
  'Geçen yıl bugün': 'This day last year',
  '{n} yıl önce bugün': 'This day {n} years ago',
  'Bir ruh hali seçip ilk anını yaz. Seneye bugün burada karşına çıkacak.':
      'Pick a mood and write your first memory. You’ll see it here again a year from now.',
  'Yeni bir hayal': 'A new dream',
  'Sıradaki hayalin': 'Your next dream',
  'Bütün hayallerim': 'All my dreams',
  'Harika': 'Great',
  'İyi': 'Good',
  'Sakin': 'Calm',
  'Yorgun': 'Tired',
  'Üzgün': 'Sad',

  // Hava durumu
  'Hava durumuna bakılıyor…': 'Checking the weather…',
  'Hava durumunu göster': 'Show the weather',
  'Açık hava': 'Clear',
  'Az bulutlu': 'Partly cloudy',
  'Bulutlu': 'Cloudy',
  'Sisli': 'Foggy',
  'Yağmurlu': 'Rainy',
  'Karlı': 'Snowy',
  'Fırtınalı': 'Stormy',
  'Hava durumu için konum izni gerekiyor. Telefonun ayarlarından açabilirsin.':
      'The weather needs location permission. You can turn it on in your phone’s settings.',
  'Konum kapalı. Açıp tekrar dene.':
      'Location is off. Turn it on and try again.',
  'Hava durumu alınamadı. İnternetini ve konumunu kontrol et.':
      'Couldn’t get the weather. Check your internet and location.',

  // Takvim
  'Takvim': 'Calendar',
  'Takvim açılamadı': 'Couldn’t open the calendar',
  'İnternet bağlantını kontrol edip tekrar dene.':
      'Check your internet connection and try again.',
  'Önceki ay': 'Previous month',
  'Sonraki ay': 'Next month',
  'Bu ay anı yok. Bir güne dokunup yazabilirsin.':
      'No memories this month. Tap a day to write one.',
  'Bu ay {n} anı': '{n} {n:memory|memories} this month',
  'anı yok': 'no memory',
  'anı var': 'has a memory',

  // Anılar
  'Anılar': 'Memories',
  'Anı': 'Memory',
  'Anı yaz': 'Write',
  'Yeni anı': 'New memory',
  'İlk sayfa seni bekliyor': 'The first page is waiting',
  'Bugün aklında kalan küçük bir şeyi yazarak başla.':
      'Start with one small thing you remember from today.',
  'Anılarında ara': 'Search your memories',
  'Böyle bir anı yok': 'No such memory',
  'Anına bir başlık ver': 'Give your memory a title',
  'Bu anı silinsin mi?': 'Delete this memory?',
  'Neler oldu?': 'What happened?',

  // Hayaller
  'Hayaller': 'Dreams',
  'Hayal': 'Dream',
  'Hayal ekle': 'Add dream',
  'Yeni hayal': 'New dream',
  'Neyi hayal ediyorsun?': 'What do you dream of?',
  'Küçük ya da büyük fark etmez. Yaz, gerçekleşince yıldızını doldur.':
      'Big or small, write it down. Fill in its star when it comes true.',
  '{n} hayalin var': 'You have {n} {n:dream|dreams}',
  '{n} hayalinden {done} tanesi gerçekleşti':
      '{done} of your {n} {n:dream|dreams} came true',
  'Hayalin gerçek oldu! 🎉': 'Your dream came true! 🎉',
  '{date} tarihinde gerçekleşti': 'Came true on {date}',
  'Gerçekleşti': 'Came true',
  'Gerçekleşti olarak işaretle': 'Mark as come true',
  'Gerçekleşmedi olarak işaretle': 'Mark as not yet true',
  'Hedef bugün': 'Target is today',
  'Yarın': 'Tomorrow',
  '{n} gün kaldı': '{n} days left',
  '{n} ay kaldı': '{n} months left',
  'Hedef tarihi geçti, yeni bir tarih seçebilirsin':
      'The target date has passed, you can pick a new one',
  'Hayalini yaz': 'Write your dream',
  'Bu hayal silinsin mi?': 'Delete this dream?',
  'Hayalin ne?': 'What’s your dream?',
  'Hedef tarihi (isteğe bağlı)': 'Target date (optional)',

  // Notlar
  'Notlar': 'Notes',
  'Not': 'Note',
  'Not al': 'Add note',
  'Yeni not': 'New note',
  'Aklında kalmasın': 'Get it off your mind',
  'Alışveriş listesi, bir fikir, unutmaman gereken bir şey: buraya yaz.':
      'A shopping list, an idea, something not to forget: write it here.',
  'Notlarında ara': 'Search your notes',
  'Böyle bir not yok': 'No such note',
  'Notunu yaz': 'Write your note',
  'Kaydetmek için bir şeyler yaz': 'Write something to save',
  'Bu not silinsin mi?': 'Delete this note?',
  'Sade': 'Plain',
  'Mercan': 'Coral',
  'Sarı': 'Yellow',
  'Yeşil': 'Green',
  'Mavi': 'Blue',
  'Mor': 'Purple',

  // Profil
  'Profil': 'Profile',
  'Adını ekle': 'Add your name',
  'Adını değiştir': 'Change your name',
  'Görünüm': 'Appearance',
  'Açık': 'Light',
  'Koyu': 'Dark',
  'Telefon': 'Phone',
  'Dil': 'Language',
  'Kayıtların nerede?': 'Where are my entries?',
  'Anıların ve hayallerin hesabında saklanır, başka telefondan girince de görünür. Notların yalnızca bu telefonda durur; uygulamayı kaldırırsan silinir.':
      'Your memories and dreams are kept in your account, so you’ll see them on another phone too. Your notes stay on this phone only and are deleted if you uninstall the app.',
  'Çıkış yap': 'Sign out',
  'Çıkış yapılsın mı?': 'Sign out?',
  'Kayıtların silinmez, tekrar girince burada olur.':
      'Your entries won’t be deleted. They’ll be here when you sign back in.',

  // Hatırlatma
  'Akşam hatırlatması': 'Evening reminder',
  'O gün anı yazdıysan bildirim gelmez.':
      'You won’t be reminded if you already wrote that day.',
  'Hatırlatma saati': 'Reminder time',
  'Her gün {time}': 'Every day at {time}',
  'Bildirim izni kapalı. Telefonun ayarlarından Senin Hayatın için açabilirsin.':
      'Notifications are off. You can turn them on for Senin Hayatın in your phone’s settings.',
  'Hatırlatma ayarlanamadı. Tekrar dene.':
      'Couldn’t set the reminder. Try again.',
  'Aklında kalan küçük bir şeyi yaz, seneye karşına çıksın.':
      'Write down one small thing. You’ll see it again next year.',
  'Günlüğünü yazman için günde bir hatırlatma':
      'One reminder a day to write in your diary',

  // Tarihler
  'Ocak': 'January',
  'Şubat': 'February',
  'Mart': 'March',
  'Nisan': 'April',
  'Mayıs': 'May',
  'Haziran': 'June',
  'Temmuz': 'July',
  'Ağustos': 'August',
  'Eylül': 'September',
  'Ekim': 'October',
  'Kasım': 'November',
  'Aralık': 'December',
  'Pazartesi': 'Monday',
  'Salı': 'Tuesday',
  'Çarşamba': 'Wednesday',
  'Perşembe': 'Thursday',
  'Cuma': 'Friday',
  'Cumartesi': 'Saturday',
  'Pazar': 'Sunday',
  'Pt': 'Mo',
  'Sa': 'Tu',
  'Ça': 'We',
  'Pe': 'Th',
  'Cu': 'Fr',
  'Ct': 'Sa',
  'Pz': 'Su',

  // Günün sözü
  'Gelecek, hayallerinin peşini bırakmayanlarındır.':
      'The future belongs to those who never give up on their dreams.',
  'Hayallerinin son kullanma tarihi yok. Derin bir nefes al ve yeniden dene.':
      'Dreams don’t expire. Take a deep breath and try again.',
  'Hayalinin peşinden gitmeye başladığın an, her şey anlam kazanır.':
      'The moment you start following your dream, everything makes sense.',
  'Hayatın senin için önemli. Onu doyasıya yaşa.':
      'Your life matters. Live it to the full.',
  'Bugünün küçük anı, yarının en güzel hatırası olabilir.':
      'Today’s small moment may be tomorrow’s best memory.',
  'Yavaş gitmek de yol almaktır.': 'Going slowly is still moving forward.',
  'Bugün kendine de bir iyilik yap.': 'Do something kind for yourself today.',
  'Her gün güzel olmayabilir, ama her günde güzel bir şey vardır.':
      'Not every day is good, but there’s something good in every day.',
  'Yazdığın her satır, ileride kendine bıraktığın bir mektup.':
      'Every line you write is a letter to your future self.',
  'Başlamak için mükemmel günü bekleme.':
      'Don’t wait for the perfect day to start.',
};
