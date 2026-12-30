import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:share_plus/share_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await MobileAds.instance.initialize();
  } catch (e) {
    debugPrint('AdMob baslatma hatasi: $e');
  }
  runApp(const KitapDunyamApp());
}

class KitapDunyamApp extends StatefulWidget {
  const KitapDunyamApp({super.key});

  @override
  State<KitapDunyamApp> createState() => _KitapDunyamAppState();
}

class _KitapDunyamAppState extends State<KitapDunyamApp> {
  bool _koyuTema = false;

  void _temaDegistir() {
    setState(() {
      _koyuTema = !_koyuTema;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kitap Dünyam',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: _koyuTema ? ThemeMode.dark : ThemeMode.light,
      home: AnaSayfa(koyuTema: _koyuTema, onTemaDegistir: _temaDegistir),
    );
  }
}

class AnaSayfa extends StatefulWidget {
  final bool koyuTema;
  final VoidCallback onTemaDegistir;

  const AnaSayfa({
    super.key,
    required this.koyuTema,
    required this.onTemaDegistir,
  });

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  int _seciliSekme = 0;
  BannerAd? _bannerAd;
  bool _reklamHazir = false;

  @override
  void initState() {
    super.initState();
    _bannerReklamYukle();
  }

  void _bannerReklamYukle() {
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) {
            setState(() => _reklamHazir = true);
          }
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sayfalar = [
      const KitaplikSekmesi(),
      const BilmeceSekmesi(),
      const SozlerSekmesi(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitap Dünyam'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(widget.koyuTema ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Tema Değiştir',
            onPressed: widget.onTemaDegistir,
          ),
        ],
      ),
      body: sayfalar[_seciliSekme],
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_reklamHazir && _bannerAd != null)
            SizedBox(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          NavigationBar(
            selectedIndex: _seciliSekme,
            onDestinationSelected: (index) {
              setState(() => _seciliSekme = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Kitaplık',
              ),
              NavigationDestination(
                icon: Icon(Icons.psychology_outlined),
                selectedIcon: Icon(Icons.psychology),
                label: 'Bilmeceler',
              ),
              NavigationDestination(
                icon: Icon(Icons.format_quote_outlined),
                selectedIcon: Icon(Icons.format_quote),
                label: 'Özlü Sözler',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class Kitap {
  final String baslik;
  final String kategori;
  final String okumaSuresi;
  final String icerik;

  const Kitap({
    required this.baslik,
    required this.kategori,
    required this.okumaSuresi,
    required this.icerik,
  });
}

const List<Kitap> ornekKitaplar = [
  Kitap(
    baslik: 'Karga ile Tilki',
    kategori: 'Klasik Masal',
    okumaSuresi: '2 dk',
    icerik:
        'Bir zamanlar bir karga, bulduğu kocaman bir peynir parçasını gagasına almış ve yüksek bir ağacın dalına konmuştu. Peynirin kokusunu alan kurnaz tilki, hemen ağacın altına geldi.\n\n'
        'Tilki başını yukarı kaldırıp tatlı bir sesle seslendi: "Günaydın sayın Karga! Tüyleriniz ne kadar da parlak, duruşunuz ne kadar asil! Eğer sesiniz de görünüşünüz kadar güzelse, bu ormanın tek kralı siz olmalısınız."\n\n'
        'Bu övgüler karşısında gururu okşanan karga, sesinin ne kadar güzel olduğunu göstermek için gagasını sonuna kadar açıp "Gak!" diye bağırdı. Gagasını açar açmaz peynir yere düştü.\n\n'
        'Tilki peyniri kaptığı gibi gülümseyerek şöyle dedi: "Sayın Karga, her dalkavuk kendisini dinleyenin sırtından geçinir. Bu ders sana bir peynire mal oldu ama ömür boyu unutmayacağın bir öğüt kazandırdı."',
  ),
  Kitap(
    baslik: 'Ya Kazan Doğurursa?',
    kategori: 'Nasreddin Hoca',
    okumaSuresi: '2 dk',
    icerik:
        'Nasreddin Hoca bir gün komşusundan ödünç olarak büyük bir kazan ister. Komşusu kazanı verir. Aradan birkaç gün geçtikten sonra Hoca, büyük kazanın içine küçük bir tencere koyarak komşusuna geri götürür.\n\n'
        'Komşusu kazanın içindeki küçük tencereyi görünce şaşırarak sorar: "Hocam bu küçük tencere nedir?"\n\n'
        'Nasreddin Hoca gayet ciddi bir tavırla: "Müjde komşu, senin kazan doğurdu!" der. Komşu bu duruma çok sevinir ve küçük tencereyi memnuniyetle kabul eder.\n\n'
        'Aradan bir ay geçer, Hoca komşusundan kazanı tekrar ister. Komşu yine doğurur ümidiyle kazanı hemen verir. Ancak aradan haftalar geçmesine rağmen kazan geri dönmez. Komşu Hoca\'nın kapısını çalıp kazanı sorunca Hoca üzgün bir yüzle: "Başın sağ olsun komşu, senin kazan öldü!" der.\n\n'
        'Komşu sinirlenir: "İlahi Hoca, hiç kazan ölür mü?" Hoca gülümseyerek cevabı yapıştırır: "Doğurduğuna inanıyorsun da öldüğüne neden inanmıyorsun?"',
  ),
  Kitap(
    baslik: 'İki Kurbağanın Mücadelesi',
    kategori: 'Kısa Öykü',
    okumaSuresi: '3 dk',
    icerik:
        'Bir gün iki kurbağa yiyecek ararken yanlışlıkla ağzına kadar sütle dolu derin bir bakracın içine düşmüş. Kenarlar çok kaygan olduğu için bir türlü dışarı tırmanamamışlar.\n\n'
        'Kurbağalardan biri bir süre çırpındıktan sonra umutsuzluğa kapılmış: "Buradan çıkmamız imkânsız, boşuna yorulmaya gerek yok" diyerek çırpınmayı bırakmış ve sütün dibine batmış.\n\n'
        'Diğer kurbağa ise pes etmeyi reddetmiş. Çıkış yolu görünmese bile bacaklarını durmadan hareket ettirmiş, saatlerce sütü çırpmaya devam etmiş. Sabaha karşı sürekli çırpılan süt katılaşıp kalın bir tereyağı tabakasına dönüşmüş.\n\n'
        'Azimli kurbağa oluşan bu katı tabakanın üzerine basıp zıplayarak bakraçtan dışarı çıkmayı başarmış. Umutsuzluğa kapılmadan çaba göstermek, en imkânsız görünen durumlarda bile yeni bir yol açar.',
  ),
];

class KitaplikSekmesi extends StatelessWidget {
  const KitaplikSekmesi({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: ornekKitaplar.length,
      itemBuilder: (context, index) {
        final kitap = ornekKitaplar[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: const Icon(Icons.auto_stories),
            ),
            title: Text(
              kitap.baslik,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('${kitap.kategori} • ${kitap.okumaSuresi} okuma'),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OkumaEkrani(kitap: kitap),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class OkumaEkrani extends StatefulWidget {
  final Kitap kitap;

  const OkumaEkrani({super.key, required this.kitap});

  @override
  State<OkumaEkrani> createState() => _OkumaEkraniState();
}

class _OkumaEkraniState extends State<OkumaEkrani> {
  double _yaziBoyutu = 18.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.kitap.baslik),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease),
            tooltip: 'Yazıyı Küçült',
            onPressed: () {
              if (_yaziBoyutu > 14) {
                setState(() => _yaziBoyutu -= 2);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            tooltip: 'Yazıyı Büyüt',
            onPressed: () {
              if (_yaziBoyutu < 28) {
                setState(() => _yaziBoyutu += 2);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Paylaş',
            onPressed: () {
              Share.share('${widget.kitap.baslik}\n\n${widget.kitap.icerik}');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Text(
          widget.kitap.icerik,
          style: TextStyle(
            fontSize: _yaziBoyutu,
            height: 1.6,
          ),
        ),
      ),
    );
  }
}

class Bilmece {
  final String soru;
  final String cevap;

  const Bilmece({required this.soru, required this.cevap});
}

const List<Bilmece> ornekBilmeceler = [
  Bilmece(
    soru: 'Ağzı var dili yok, nefesi var canı yok, derisi var kanı yok. Bu nedir?',
    cevap: 'Körük (veya Balon)',
  ),
  Bilmece(
    soru: 'Çarşıdan aldım bir tane, eve geldim bin tane. Bu nedir?',
    cevap: 'Nar',
  ),
  Bilmece(
    soru: 'Gündüz yatar, gece kalkar; dünyaya ışık saçar. Bu nedir?',
    cevap: 'Ay ve Yıldızlar',
  ),
  Bilmece(
    soru: 'Kuyruğu var at değil, kanadı var kuş değil. Bu nedir?',
    cevap: 'Balık',
  ),
  Bilmece(
    soru: 'Bilgi verir herkese, en güzel dosttur bize. Bu nedir?',
    cevap: 'Kitap',
  ),
];

class BilmeceSekmesi extends StatefulWidget {
  const BilmeceSekmesi({super.key});

  @override
  State<BilmeceSekmesi> createState() => _BilmeceSekmesiState();
}

class _BilmeceSekmesiState extends State<BilmeceSekmesi> {
  final Set<int> _acikCevaplar = {};

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: ornekBilmeceler.length,
      itemBuilder: (context, index) {
        final bilmece = ornekBilmeceler[index];
        final acik = _acikCevaplar.contains(index);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bilmece #${index + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  bilmece.soru,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),
                if (acik)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Cevap: ${bilmece.cevap}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: Icon(acik ? Icons.visibility_off : Icons.visibility),
                      label: Text(acik ? 'Cevabı Gizle' : 'Cevabı Gör'),
                      onPressed: () {
                        setState(() {
                          if (acik) {
                            _acikCevaplar.remove(index);
                          } else {
                            _acikCevaplar.add(index);
                          }
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

const List<String> ozluSozler = [
  'Kitapsız yaşamak kör, sağır, dilsiz yaşamaktır. — Seneca',
  'Bir kitap, içimizdeki donmuş denize inen bir baltadır. — Franz Kafka',
  'Okumak, başka birinin zihninde düşünmektir. — Arthur Schopenhauer',
  'İyi bir kitap, iyi bir arkadaştır. — Bernardin de Saint-Pierre',
  'Hayatta en hakiki mürşit ilimdir. — Mustafa Kemal Atatürk',
];

class SozlerSekmesi extends StatelessWidget {
  const SozlerSekmesi({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: ozluSozler.length,
      itemBuilder: (context, index) {
        final soz = ozluSozler[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  soz,
                  style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: const Icon(Icons.share),
                    tooltip: 'Sözü Paylaş',
                    onPressed: () => Share.share(soz),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
