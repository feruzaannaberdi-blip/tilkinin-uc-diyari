# Vize Raporu Taslağı (LaTeX şablonuna aktarılacak)

> Bu dosya şablondaki bölümlere göre doldurulmuş bir taslaktır. `[KÖŞELİ]` yerleri sen dolduracaksın.
> Editörde test etmediğim şeyleri "Beta durumu" bölümünde `(test et)` diye işaretledim, test ettikten sonra güncelle.
> Teslim: yalnızca PDF, dosya adı `AdSoyad_OgrenciNo_Vize.pdf`. Mavi Rehber kutularını ve gri yer tutucuları sil, LaTeX'i iki kez derle.

---

## Oyun Özeti

**Oyunun fikri:** Oyuncu, kırmızı atkılı küçük bir tilkiyi yönetir. Çöl, orman ve sonbahar diyarlarından geçen yolculukta jeton toplar, tuzaklardan kaçar ve her seviyenin sonundaki kapıya ulaşır. Hedef, canlarını kaybetmeden üç seviyeyi bitirmektir. Son seviyede ana yolun yanı sıra çift zıplama isteyen, jetonla dolu bir bonus rota vardır.

| | |
|---|---|
| Tür | 2D Platform |
| Kamera | Yandan görünüm |
| Sanat stili | Pixel art, hazır varlık (Kenney) ve yapay zekâ ile üretilmiş varlıklar |
| Hedef oyun süresi | 5–8 dakika |

## Hikaye ve Bağlam (Geçici)

| | |
|---|---|
| Oyunun çalışma adı | [Tilkinin Üç Diyarı] |
| Ana karakterin adı | [Kızıl] |
| Karakter kim? | Kızıl, boynunda kırmızı atkı taşıyan küçük, çevik bir tilkidir. Meraklı ve cesurdur, yüksek yerlere tırmanmayı sever. |
| Karakter ne istiyor? | Kış gelmeden evine, sonbahar ormanının kalbindeki yuvasına dönmek istiyor. |
| Dünya / ortam | Gökyüzü ve çim ovaları, çöl, sonbahar ormanı |

**Arka plan hikâyesi:** Kızıl, uzak bir diyarda yiyecek aramaya çıkmışken fırtına yüzünden yolunu kaybeder. Eve dönmenin tek yolu, eski kapıların açtığı üç diyardan geçmektir. Yol boyunca eski tuzaklar, dikenler ve dönen testereler kapıları korur.

**Oyun öğeleriyle bağlantı:**
- **Jetonlar:** Kızıl'ın kış için topladığı erzak ve altın taneleridir.
- **Tuzaklar:** Eski bekçilerin yolu korumak için kurduğu düzeneklerdir. Dikenler önce titreyerek ve kızararak uyarır.
- **Bitiş kapısı ve geçiş videosu:** Kapı bir sonraki diyarı açar. Çölden ormana geçiş videosu Kızıl'ın yolculuğunu anlatır.

**Sonradan geliştirebileceğim fikirler:** (1) Kızıl'a düşman olarak gece bekçileri eklemek, (2) farklı diyarlara özel yetenekler, (3) seviye sonlarında hikâye diyalogları.

---

## Başlangıç Projesi ve Yaptığım Değişiklikler

### Değişiklik Özeti

| Alan | Başlangıçta ne vardı? | Ben ne yaptım? | Dosya / sahne |
|---|---|---|---|
| Karakter hareketi | Koşma, zıplama, çift zıplama kapalı | Çift zıplamayı varsayılan açtım. Üst rota ve bonus jetonlar bunu gerektirir | `player.gd` |
| Seviyeler | 2 örnek seviye | Level_01'i yeniden tasarladım, Level_02'ye kapı ve geçiş videosu ekledim, Level_03'ü sıfırdan yaptım (48 tile) | `Level_01/02/03.tscn` |
| Tilemap / karolar | 64x64 Kenney karoları | Kum, kar, taş, tuğla karoları, ayrıca yeni sonbahar tilesheet'i (64x64, 8 karo), Decor katmanı | `Level_01.tscn`, `Level_03.tscn` |
| Tuzaklar | Sabit tuzak karoları | Animasyonlu diken, hareketli testere, hareketli platform | `SpikeTrap`, `SawTrap`, `MovingPlatform` |
| Düşmanlar | Yok | Düşman eklenmedi | – |
| Jeton / skor | Jeton toplama ve skor | Level_03'te tuzaklı jeton ve bonus rota jetonları | `Level_03.tscn` |
| Arayüz (UI) | Skor göstergesi | Can sayacı (3 kalp), game over, Esc duraklatma menüsü | `GameUI.gd`, `GameManager.gd`, `PauseMenu.tscn` |
| Ses ve müzik | 4 ses efekti | Değişmedi | – |
| Video / sahne geçişi | Seviye 1 sonunda örnek video | Level_02 → Level_03 yeni geçiş videosu | `LevelEndVideo.tscn` |
| Karakter görseli | Kenney karakteri | Yapay zekâ ile üretilmiş tilki spritesheet'i | `fox_character.png` |

### Değiştirdiğim Parametreler

| Parametre | Başlangıç | Benim değerim | Neden? |
|---|---|---|---|
| `move_speed` | 400 | 400 (değişmedi) | Seviye boşlukları bu hıza göre tasarlandı |
| `jump_force` | 650 | 650 (değişmedi) | Tek zıplama ana yoldaki 1,5 tile'lık yükseltileri aşmaya yeter |
| `gravity` | 30 | 30 (değişmedi) | Zıplama ve düşme hissi dengeli |
| `double_jump` | kapalı | **açık** | Üst rota ve bonus jetonlar için gerekli |
| `max_jump_count` | 2 | 2 (değişmedi) | Çift zıplama için yeterli |
| Can sayısı (`max_lives`) | – | 3 | Yeni eklenen can sistemi |

Zıplama değerleriyle ulaşılan mesafeler: tek zıplamada yaklaşık 117 piksel yükseklik (1,8 tile) ve yaklaşık 289 piksel yatay mesafe (4,5 tile). Seviye tasarımı bunlara göre yapıldı: ana yolda en fazla 4 tile boşluk ve 1,5 tile yükselti, daha zor kısımlar bonus rotada.

### Yeni Eklediğim veya Düzenlediğim Dosyalar

| Dosya | Ne işe yarıyor? | Yeni / Düzenlendi |
|---|---|---|
| `SpikeTrap.tscn`, `SpikeTrap.gd` | Gizli, uyarı (titreme ve kırmızı), aktif döngüsü. `Traps` grubunda | Yeni |
| `SawTrap.tscn`, `SawTrap.gd` | İki nokta arasında Tween ile gidip gelen, sürekli dönen testere | Yeni |
| `MovingPlatform.tscn`, `MovingPlatform.gd` | Çukur üstünde yatay giden platform | Yeni |
| `Level_03.tscn` | 48 tile'lık yeni seviye, bonus rota, ritimli tuzaklar | Yeni |
| `LevelEndVideo.tscn`, `LevelEndVideo.gd` | Seviye geçiş videosu | Yeni |
| `PauseMenu.tscn`, `PauseMenu.gd` | Esc ile duraklatma menüsü (autoload) | Yeni |
| `fox_character.png` | Yeni karakter spritesheet'i | Yeni |
| `autumn_tilesheet.png` | Yeni tilesheet | Yeni |
| `level2_to_level3.ogv` | Geçiş videosu | Yeni |
| `bg_level1_sky.jpg`, `bg_level2_desert.jpg`, `bg_level3_autumn.jpg` | ParallaxBackground görselleri | Yeni |
| `player.gd`, `player.tscn` | Çift zıplama açık, can kaybı, tilki sprite'ı ve çarpışma | Düzenlendi |
| `GameManager.gd`, `GameUI.gd`, `LevelFinishDoor.gd` | Can sistemi, kalpler, kapıda video | Düzenlendi |
| `Level_01.tscn`, `Level_02.tscn` | Yeni tasarım, arka plan, tuzaklar, kapı | Düzenlendi |
| `project.godot` | `PauseMenu` autoload'u | Düzenlendi |

### Kullandığım Kaynaklar ve Yardım
- Başlangıç projesi: Platformer 2D Starter Kit (Games2Play Studios), görseller Kenney.nl.
- Yapay zekâ yardımı (Cursor): tilki spritesheet'i, sonbahar tilesheet'i ve geçiş videosu yapay zekâ ile üretildi. Kod yazımı ve seviye düzenlemelerinde yapay zekâ asistanından yardım aldım. [Hangi kısımları kendin yazdığını ekle.]
- Arka plan görselleri: [Kaynağını ve lisansını yaz.]

---

## Oynanış

### Oyunun Hedefi
Oyuncu, üç seviyenin sonundaki kapıya ulaşarak kazanır. Tuzağa değip üç canı da kaybederse kaybeder ve oyun Level_01'den yeniden başlar.

### Karakter Hareketleri
| Hareket | Nasıl çalışıyor? | Durum |
|---|---|---|
| Koşma | `move_speed = 400` | Yapıldı |
| Zıplama | `jump_force = 650`, zıplarken sprite esner | Yapıldı |
| Çift zıplama | Havada ikinci zıplama, varsayılan açık | Yapıldı |

### Can ve Ölüm
3 canla başlanır. Tuzağa değince bir can gider, karakter küçülerek kaybolur ve seviyenin doğma noktasında yeniden doğar. Canlar bitince oyun ilk seviyeden başlar. Skor ve canlar seviyeler arasında taşınır.

### Toplanabilirler ve Düşmanlar
Düşman eklenmedi.

| Ad | Ne yapıyor? | Durum |
|---|---|---|
| Jeton | Toplanınca skor artar | Başlangıçtan |
| Tuzaklı jeton | Aktif tuzakların arasında, risk alınarak toplanır (Level_03) | Yapıldı |
| Bonus rota jetonları | Üst rotada 5 ekstra jeton (Level_03) | Yapıldı |

---

## Seviyeler ve Tuzaklar

### Seviye Listesi
| No | Kısa açıklama | İçindeki tuzak / hareketli öğe | Durum |
|---|---|---|---|
| 1 | Çim, kum ve kar zeminli yeniden tasarlanmış seviye, tuğla merdiven, dikenli çukur | 2 animasyonlu diken, çukurda statik dikenler | Yapıldı |
| 2 | Çöl temalı seviye, çukur ve platformlar. Sonunda geçiş videosu | 2 animasyonlu diken, çukurda statik dikenler | Yapıldı |
| 3 | Sonbahar teması, 48 tile, iki rotalı | Ritimli 3 diken, 4 diken, hareketli testere, hareketli platform, çukur dikenleri | Yapıldı |

### Tuzaklar
| Tuzak | Nasıl çalışıyor? | Godot'da nasıl animasyon verdim? | Hasar |
|---|---|---|---|
| Zemin dikenleri | Gizli (1–2 sn), uyarı (0,5–0,6 sn, titreme ve kırmızı renk), aktif (0,6–1 sn) | `Tween` ile sprite hareketi, renk ve titreme. Çarpışma aktifken açılır | Ölüm |
| Hareketli testere | İki nokta arasında gidip gelir ve döner | `Tween` (konum, SINE), ayrı `Tween` ile dönme | Ölüm |
| Hareketli platform | Çukur üstünde yatay gider | `Tween` (SINE, uçlarda bekleme), `AnimatableBody2D` | – |
| Çukur dikenleri | Statik dikenler | `Traps` katmanındaki TileMapLayer | Ölüm |

### Tilemap, Tileset ve Spritesheet

**Görsel dosyaları envanteri:**

| Dosya | Boyut (px) | Karo / kare | Adet | Kaynak, lisans |
|---|---|---|---|---|
| `platformPack_tilesheet.png` | 896x448 | 64x64 | 98 | Kenney.nl (başlangıç) |
| `platformerPack_character.png` | 384x192 | 96x96 | 4 kare | Kenney.nl (başlangıç, artık kullanılmıyor) |
| `fox_character.png` | 384x96 | 96x96 | 4 kare | Yapay zekâ ile üretildi (Cursor), Python/PIL ile düzenlendi |
| `autumn_tilesheet.png` | 256x128 | 64x64 | 8 | Yapay zekâ ile üretildi (Cursor), Python/PIL ile düzenlendi |

**Tilemap ve TileSet soruları:**

| Soru | Cevabım |
|---|---|
| Karo boyutunu değiştirdim mi? | Hayır, 64x64 kaldı. `texture_region_size` her iki tilesheet'te de 64x64 ve görselle uyuşuyor. |
| Kaç TileMapLayer ve ne için? | Üç: `Ground` (zemin ve platformlar), `Traps` (çukur dikenleri), `Decor` (çit ve çalı, çarpışmasız). |
| Hangi karolara çarpışma verdim? | Katı karolara tam kare poligon, tek yönlü platform karolarına (plank, kum, kar) üst yarı poligon (`one_way`). `Physics Layer 0` kullanıldı. |
| Tuzak karoları `Traps` grubuna nasıl bağlı? | `Traps` TileMapLayer düğümü `Traps` grubunda. Oyuncunun `Collision` alanı bir gövdeye girince `body_entered` ile ölüm tetiklenir. |
| Arka plan veya dekor katmanı? | `Decor` katmanı `z_index = -1`, ayrıca `ParallaxBackground` ile uzak arka plan görseli (hareket ölçeği 0,1–0,15). |
| Terrain veya karo animasyonu? | Kullanmadım. |
| Seviyeyi nasıl çizdim? | Karo karo, koordinatlarla. [Editörde elle düzelttiysen yaz.] |

**Karakter spritesheet soruları:**

| Soru | Cevabım |
|---|---|
| `SpriteFrames` kare tanımı | 96x96 kareler, `AtlasTexture` ile: Idle (0,0), Jump (96,0), Walk (192,0 ve 288,0) |
| Animasyon adları ve FPS | Idle (1 kare), Walk (2 kare, 5 FPS x 1,5 hız), Jump (1 kare), hepsi 5 FPS |
| Yeni animasyon? | Hayır. Zıplama ve ölüm için kod ile Tween (esneme ve küçülme) kullandım. |
| Düşman veya tuzak spritesheet'i | Ayrı spritesheet yok, tuzaklar Kenney tilesheet'inden. |
| Texture Filter | `AnimatedSprite2D` için `Nearest` ayarlandı. |

### Kontroller
| Eylem | Tuş |
|---|---|
| Hareket | A / D veya yön tuşları |
| Zıplama | Boşluk veya W (havada tekrar basınca çift zıplama) |
| Duraklat | Esc |
| Videoyu atla | Enter / Boşluk |

### Godot Proje Yapısı
Başlangıç sahneleri: `player.tscn`, `Coin.tscn`, `LevelFinishDoor.tscn`, `Level_01.tscn`, `Level_02.tscn`. Kendi eklediklerim: `SpikeTrap.tscn`, `SawTrap.tscn`, `MovingPlatform.tscn`, `LevelEndVideo.tscn`, `Level_03.tscn`, `PauseMenu.tscn` (autoload).

---

## Beta Durumu
- **Şu an çalışanlar:** [Editörde test ettikten sonra doldur.] Karakter ve animasyonları, 3 seviye, tuzaklar, geçiş videosu, can sistemi, duraklatma menüsü.
- **Yapılıyor:** [Varsa yaz.]
- **Kesilenler:** Düşmanlar (zorunlu değil), müzik.
- **Bilinen hatalar:** [Test sırasında bulduklarını yaz.] Olası kontrol noktaları: çukurdaki hareketli platformun zamanlaması, Level_03 bonus rota erişilebilirliği, Level_01 ve 02'de çift zıplamanın kolaylaştırması.

## Final İçin Yapılacaklar
| Tarih | İş |
|---|---|
| [gg.aa] | [Seviye dengesi ve test] |
| [gg.aa] | [Müzik / ses ekleme] |
| [gg.aa] | [Hikâye diyalogları] |

---

## Seviye Bazında Yenilikler

### Seviye 1
**Yenilikler:** Seviye baştan tasarlandı: çim, kum ve kar zemin, tuğla merdiven, dikenli çukur ve ortasında plank platform. İki animasyonlu diken, dört jeton, çit ve çalı dekoru, ParallaxBackground (gökyüzü).
**Başlangıçtaki hali:** [Orijinal Level_01'in ekran görüntüsünü ekle.]
Görseller: `seviye1_yenilik1.png`, `seviye1_yenilik2.png`

### Seviye 2
**Yenilikler:** Çöl gün batımı arka planı, iki animasyonlu diken, bitişe kapı ve Level_03 geçiş videosu.
**Başlangıçtaki hali:** Kapı yoktu, seviye sondaydı ve "STARTER KIT BY G2P STUDIOS" yazısı vardı. Yazıyı kaldırdım.
Görsel: `seviye2_yenilik1.png`

### Seviye 3
**Yenilikler:** Sonbahar teması, 48 tile uzunluk. Ritimli üç diken, hareketli testere, hareketli platform, alçak tuğla duvar, iki sandıklı bonus rota, tuzaklı jeton ve 11 jeton.
**Başlangıçtaki hali:** Yoktu, sıfırdan eklendi.
Görseller: `seviye3_yenilik1.png`, `seviye3_yenilik2.png`

## Ekran Görüntüleri (en az 4)
1. Oynarken Level_01 veya Level_03'ün genel görünümü
2. Godot'ta `TileMapLayer` ve tilesheet paleti
3. Animasyonlu tuzak, tercihen uyarı ve aktif anı yan yana
4. Yenilik önce/sonra (Level_01 orijinal ve yeni)
5. (İsteğe bağlı) Yeni tilki karakteri, testere, hareketli platform, can sayacı ve duraklatma menüsü

## Oynanış Videosu
- **Bağlantı (Teams):** [Teams klasörüne yükle, öğretim üyesine erişim izni ver, linki yapıştır]
- **Videoda gösterilecekler (2–3 dk):** Koşma, zıplama, çift zıplama, 3 seviyede animasyonlu tuzaklar, jeton ve skor, can sayacı ve game over, Esc menüsü, Level_02 kapısında geçiş videosu, Level_03'ün testere, platform ve bonus rotası.
- **Sürüm:** [tarih, beta]

## Kaynaklar
- Platformer 2D Starter Kit, Games2Play Studios: [lisans ve bağlantı].
- Kenney.nl platformer varlıkları: CC0 (kendi sayfasından doğrula).
- Tilki spritesheet'i, sonbahar tilesheet'i ve geçiş videosu: yapay zekâ ile üretildi (Cursor), kendi eserim olarak kullanıldı.
- Arka plan görselleri (3 adet): [kaynak, yazar ve lisansı yaz].
- Ses efektleri: başlangıç projesinden.
