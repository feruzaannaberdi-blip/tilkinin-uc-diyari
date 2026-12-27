# Tilkinin Üç Diyarı: Yapım Kılavuzu (Hangi özellik nasıl yapıldı?)

Bu belge, projedeki her değişikliğin Godot 4.7 editöründe **elle nasıl yapılacağını** adım adım anlatır.
"Bunu nasıl yaptın?" sorusuna her bölümün sonundaki **Kısa cevap** kutusuyla yanıt verebilirsin.

> Dürüst not: Bu özelliklerin kodunu ve sahne dosyalarını Cursor (yapay zekâ asistanı) ile birlikte yazdım.
> Görseller ve videolar yapay zekâ ile üretildi, Python (PIL, ffmpeg) ile düzenlendi.
> Seviyelerdeki karo koordinatları editörde fareyle çizmek yerine betikle yazıldı; aşağıda her ikisini de
> ("editörde elle" ve "ben nasıl yaptım") anlattım.

---

## 0. Genel bakış

| Özellik | Ana dosyalar |
|---|---|
| Tilki karakter | `Assets/Spritesheet/fox_character.png`, `Scenes/Prefabs/player.tscn`, `Scripts/player.gd` |
| Seviyeler | `Scenes/Levels/Level_01.tscn`, `Level_02.tscn`, `Level_03.tscn` |
| Dikenli tuzak | `Scenes/Prefabs/SpikeTrap.tscn`, `Scripts/SpikeTrap.gd` |
| Testere ve hareketli platform | `SawTrap.tscn/.gd`, `MovingPlatform.tscn/.gd` |
| Alev tuzağı | `FlameTrap.tscn`, `Scripts/FlameTrap.gd` |
| Bekçi Kurt ve kozalak | `Enemy.tscn/.gd`, `Projectile.tscn/.gd`, `wolf_enemy.png`, `pinecone.png` |
| Yarım kalp can sistemi | `Scripts/GameManager.gd`, `player.gd`, `GameUI.gd`, `PauseMenu.gd` |
| Hareketli arka plan | `Scripts/BackgroundDrift.gd`, `bird.png`, `leaf.png`, seviye sahneleri |
| Videolar | `LevelEndVideo.tscn`, `Level3EndVideo.tscn`, `Assets/Video/*.ogv` |
| Duraklatma menüsü | `Scenes/Managers/PauseMenu.tscn`, `Scripts/PauseMenu.gd` |
| Başlangıç menüsü ve hikâye | `Scenes/UI/MainMenu.tscn`, `StoryIntro.tscn`, `Scripts/MainMenu.gd`, `StoryIntro.gd` |
| Müzik ve kısa sesler | `Scripts/AudioManager.gd`, `LevelAmbience.gd`, `Assets/Sound/` |
| Can kalbi | `Scenes/Prefabs/Heart.tscn`, `Scripts/Heart.gd`, `GameManager.add_life()` |
| Çöl kumu | `Assets/Textures/level2_sand.png`, `Level_02.tscn` |

Projede üç **Autoload** (her sahnede hazır bekleyen) yönetici var: `GameManager`, `SceneTransition`, `AudioManager`
(ve `PauseMenu`). Bunlara dokunmadan, üzerine ekleme yaptım.

---

## 1. Karakter: tilki (Kızıl)

### 1.1 Görsel
1. Cursor'ın görsel üretme aracıyla 4 pozlu tilki çizdirdim: Idle, Jump, Walk1, Walk2.
2. Python (PIL) ile arka planı temizleyip 96x96'lık karelere yerleştirdim: `fox_character.png` (384x96).

### 1.2 Godot'ta animasyon
1. `player.tscn` sahnesini aç, `AnimatedSprite2D` düğümünü seç.
2. Inspector'da **Sprite Frames** > **New SpriteFrames** (hazır varsa tıkla). Alt panelde **SpriteFrames** açılır.
3. `Idle`, `Walk`, `Jump` animasyonlarını oluştur. Her birine kare eklerken **Add frames from Sprite Sheet** de kullanabilirsin:
   dosya olarak `fox_character.png` seç, yatay 4, dikey 1 böl, kareleri seç.
4. Kareler: Idle = 1. kare, Jump = 2. kare, Walk = 3. ve 4. kare. Hız (FPS) = 5.
5. Pikseller bulanık görünmesin diye `AnimatedSprite2D` > **CanvasItem > Texture > Filter = Nearest**.
6. `CollisionShape2D` ve `Collision` (Area2D) boyutunu tilkiye göre küçülttüm.

### 1.3 Çift zıplama
`player.gd` içinde `double_jump` değişkenini varsayılan olarak `true` yaptım. Başlangıç projesi bu özelliği zaten
destekliyordu (`max_jump_count = 2`); ben yalnızca açtım.

### 1.4 Zıplama tuşları
**Project > Project Settings > Input Map** > `jump` eylemi: Boşluk + W + Yukarı ok tuşları ekledim.

> **Kısa cevap:** Yapay zekâ ile tilki spritesheet'i ürettim, Godot'ta `AnimatedSprite2D` içinde `AtlasTexture` ile
> kare kare tanımladım (Idle, Walk, Jump, 5 FPS), çift zıplamayı açtım, filtreyi Nearest yaptım.

---

## 2. Tilemap ve seviye yapımı

### 2.1 TileSet'i hazırlama
1. Seviye sahnesinde `TileMapLayer` düğümü seç, Inspector'da **Tile Set > New TileSet**.
2. TileSet'te **Tile Size = 64x64**.
3. **Physics Layers** > **Add Element** (Layer 0). Çarpışma istenecek karolar için kullanılır.
4. Alt panelde **TileSet** sekmesi: `+` ile `platformPack_tilesheet.png` (Kenney) ve `autumn_tilesheet.png` ekle.
   **Texture Region Size = 64x64** olmalı; görsel boyutuyla uyuşmalı.
5. Her karo için **Physics > Physics Layer 0** altında poligon çiz:
   - Zemin, tuğla, sandık: tam kare poligon.
   - Plank, kum, kar (üstten geçilen platformlar): üst yarıyı kaplayan poligon ve **One Way** işaretli.

### 2.2 Üç katman
| Katman | Ne için? | Ayar |
|---|---|---|
| `Ground` | Zemin, duvar, platform | Physics Layer 0 |
| `Traps` | Çukur dibindeki statik dikenler | Düğüm **Traps grubunda** |
| `Decor` | Çit, çalı (çarpışmasız) | `z_index = -1` |

### 2.3 Karo çizmek
- **Editörde elle:** `TileMapLayer` seç, alttan **TileMap** sekmesi, kalem aracıyla sol fare tuşu çizer, sağ tuş siler.
- **Ben nasıl yaptım:** Her karonun koordinatını (x, y) betikle hesaplayıp `tile_map_data` alanına yazdım. Yinelenen zemin
  sütunlarını elle tek tek çizmek yerine döngüyle ürettim. Sonuç editörde çizmekle aynı: Godot `TileMapLayer` verisi.

### 2.4 Tuzak karosu neden öldürüyor?
`Traps` katmanı düğümü **Traps** grubunda. Oyuncunun içindeki `Collision` (Area2D) bir cisme girdiğinde `body_entered`
tetiklenir ve `player.gd` cisim **Traps** grubundaysa hasar işler. Bu yüzden her tuzak, düşman ve kozalak Traps grubunda.
Grup eklemek: düğümü seç > **Node** sekmesi (Inspector yanında) > **Groups** > `Traps` > **Add**.

### 2.5 Arka plan (parallax)
1. Seviye kök düğümüne `ParallaxBackground` ekle.
2. Altına `ParallaxLayer`, onun altına `Sprite2D` (arka plan görseli: `bg_level1_sky.jpg` vb.) ekle.
3. `ParallaxLayer` > **Motion > Scale** = (0.08, 0) gibi küçük bir değer: kamera ilerledikçe arka plan daha yavaş kayar.
4. Arka plan görsellerini (3 seviye ve menü için) yapay zekâ ile ürettim.

### 2.6 Level_02 kum rengi
Kenney'deki yürünür karo yeşil otlu. Çöl bölümünde bu otu kaldırıp turuncu-sarı kum koydum.
Ortak `platformPack_tilesheet.png` dosyasına dokunmadım, çünkü Seviye 1 aynı karoları kullanıyor.

1. Kum karosunun (dalgalı üst + gövde) ve tek yönlü yarım karosunun kopyasını aldım.
2. Python ile açık bej pikselleri, `bg_level2_desert.jpg` kumullarına yakın turuncu-sarıya boyadım.
3. Sonucu `Assets/Textures/level2_sand.png` (64x128, iki karo) olarak kaydettim.
4. Level_02 TileSet'ine ikinci bir atlas kaynağı ekledim. Tam karoya kare çarpışma, yarım karoya tek yönlü poligon verdim.
5. Bölümün bütün yürünür yüzeyini ve üstteki tek yönlü tahtaları bu kaynağa bağladım. Altındaki toprak karosu (Kenney dolgu) aynı kaldı.

> **Kısa cevap:** 64x64 Kenney ve sonbahar karolarıyla TileSet kurdum, çarpışma poligonları ve tek yönlü platformlar
> tanımladım, `Ground`, `Traps` ve `Decor` olarak üç `TileMapLayer` kullandım. Tuzaklar `Traps` grubunda; oyuncuya
> değince hasar çalışıyor.

---

## 3. Seviyeler

### 3.1 Level_01 (yeniden tasarım)
1. Çim, kum ve kar zeminle başlangıç, tuğla merdiven, ortada dikenli bir çukur ve üzerinde plank platform çizdim.
2. 2 animasyonlu diken (`SpikeTrap`), 4 jeton, kapı yerleştirdim.
3. `Decor` katmanına çit ve çalı koydum.

**Uyarı tabelası (Level_01)**
1. Kök düğüme `Node2D` ekleyip adını `WarningSign` yaptım, konumu (736, 448): zeminin üstü, ilk dikenin biraz gerisi.
2. Altına `Polygon2D` düğümleri: direk, siyah kenar, sarı yüz, siyah çerçeve, iç sarı yüz (hepsi dikdörtgen),
   altta siyah çizgi ve dört siyah üçgen (diken).
3. Sarı alana `Label` ekleyip "ROAD / SPIKES / AHEAD" yazdım (font: Star Choco, 14 punto, siyah).
4. Boyutu büyütmek için `WarningSign` düğümünün **Scale** değerini artır.

### 3.2 Level_02 (yaklaşık 96 karo)
Başlangıçtaki 32 karoluk seviyeyi önce uzatıp zorlaştırdım, sonra sonuna bir çatal ve düz bir bitiş ekledim.
Sıra:
1. **Başlangıç:** düz zemin, 2 animasyonlu diken.
2. **1. çukur (4 karo)** dikenli; üstten geçmek için zıplamak yeter.
3. **1. Bekçi Kurt** (x=1184).
4. **2. çukur (7 karo)**: tek zıplamayla geçilmez; üstünde `MovingPlatform` (x=1536, 256 px gider gelir) bekler.
5. **İki alev menfezi** (x=2144 ve 2336); biri yarım döngü geç başlar (`start_delay = 1.95`).
6. **3. çukur (2 karo)**.
7. **Basamaklı yüksek bölüm** ve üstünde yatay giden `SawTrap` (x=2848, 192 px).
8. **2. Bekçi Kurt** (x=3488).
9. **Kalbe giden düzlük:** üçüncü alev (x=4128). Dikenlerin hemen önünde değil; kalbe yürürken geçilir.
10. **Çatal:** basamaklardan sonra yol ikiye ayrılır.
    - Alçak yol: 3 karoluk diken çukuru.
    - Yüksek yol: tek yönlü kum tahtaları, bir jeton (x=4640) ve yatay testere (x=4672).
    - Can kalbi (x=4440, y=390), üst geçidin başladığı köşenin altında, basamağın yüzüne yaslı.
11. Çatallar birleşince 2 karoluk son bir çukur gelir.
12. **3. Bekçi Kurt** (x=5792, `patrol_distance` = 90, sola bakar). Devriyesi çukura ve sağ duvara inmez.
13. Kapı (x=5984). Kamera sınırı: `Limit Right = 6112`. Sağda, sol kenarla aynı karodan bir duvar var.
14. 12 jeton. Yüzeyin tamamı turuncu-sarı kumdur (bölüm 2.6).

Kapı videoyu oynatır: `LevelFinishDoor` düğümünde **End Video = LevelEndVideo.tscn**.

### 3.3 Level_03 (yaklaşık 92 karo)
1. Sıfırdan yaptım: sonbahar tilesheet'i, `Decor` katmanı. Uzatılan kısım da aynı sonbahar karolarıyla çizildi; Kenney çim karosu kullanılmadı.
2. Ana yol: ritimli 3 diken, tuzaklı jeton, alçak duvar, çukur ve hareketli platform.
3. Eski üst rota (çift zıplama gerekir): plank platformlar, üst üste iki sandık, 5 ekstra jeton.
4. Bekçi Kurt kapıdan önce değil, yolun ortasında (x=3328, `patrol_distance` = 130, `throw_range` = 280).
5. Son çatal, Seviye 2 ile aynı fikirde: alçak yol dikenli çukur, yüksek yol tek yönlü sonbahar tahtası + jeton (x=4384) + testere (x=4416).
6. Can kalbi, son çukurdan sonraki düzlükte (x=5472, y=390).
7. Kapı x=5728, kamera sınırı 5856, sağda sonbahar duvar karosu.
8. Kapı `Level3EndVideo.tscn` bitiş videosunu oynatır. Sonraki sahne yok; video bitince `GameManager.reset()` ile ana menüye döner.

### 3.4 Bir seviyeye öğe eklemek (hepsi için ortak)
1. **FileSystem** panelinde prefab'ı (ör. `Enemy.tscn`) sahneye sürükle-bırak.
2. Konumu Inspector > **Transform > Position** ya da fareyle ayarla.
3. Ayarlar Inspector'da (**Export** değişkenleri) görünür.

---

## 4. Tuzaklar

### 4.1 SpikeTrap (animasyonlu diken)
**Sahne:** `StaticBody2D` (Traps grubunda) > `Sprite2D` (diken karosu) + `CollisionShape2D`.
**Betik mantığı** (`SpikeTrap.gd`):
1. Başta dikenler zeminin içine gömülü, çarpışma kapalı.
2. `create_tween().set_loops()` ile sonsuz döngü: bekle (`hidden_time`) > uyarı: renk kırmızıya döner, yukarı çıkar,
   titrer (`shake()`) > aktif: tam çıkar ve `CollisionShape2D.disabled = false` > bekle (`active_time`) > geri çekil.
3. Çarpışma sadece aktifken açık; bu yüzden dikenin üstünden gizliyken geçebilirsin.
4. `start_delay` ile birden fazla diken aynı anda hareket etmez (ritim).

### 4.2 SawTrap (testere)
**Sahne:** `AnimatableBody2D` (Traps) > `Sprite2D` + dairesel çarpışma.
**Betik:** İki ayrı Tween: biri `position`'ı başlangıç ile `başlangıç + move_offset` arasında SINE geçişiyle gidip getirir,
ikincisi `Sprite2D`'yi sürekli döndürür. `AnimatableBody2D` ve `TWEEN_PROCESS_PHYSICS` kullanıldı, çünkü fizik gövdesi
hareket ederken oyuncuyu doğru taşısın/itsin.

### 4.3 MovingPlatform (hareketli platform)
`AnimatableBody2D` > iki plank `Sprite2D` + tek yönlü (one way) çarpışma. Betik, `SawTrap`'a benzer: iki uç arasında
SINE ile gider, uçlarda `pause_time` kadar bekler. Oyuncu üstünde durunca platformla birlikte taşınır.

### 4.4 FlameTrap (alev, yeni)
**Sahne:** `StaticBody2D` (Traps grubunda):
- `Vent` (`Polygon2D`): koyu gri menfez.
- `Flame` (`CPUParticles2D`): yukarı doğru uçan alev. **Material** = `CanvasItemMaterial`, **Blend Mode = Add** (parlak görünür).
  Doku olarak mevcut `CloudTexture.png`, renk için `Gradient` (sarı > turuncu > kırmızı, şeffaflaşan).
- `Embers` (`CPUParticles2D`): uyarıda çıkan küçük kıvılcımlar.
- `CollisionShape2D`: 36x104 dikdörtgen, alevin üstünde, **başta kapalı**.

**Betik** (`FlameTrap.gd`): `off_time` (2 sn) bekle > uyarı `warning_time` (0,7 sn): menfez kırmızı, titreme, kıvılcım >
aktif `active_time` (1,2 sn): `Flame.emitting = true` ve `CollisionShape2D.disabled = false` > kapat ve başa dön.
Tek bir sonsuz `Tween` döngüsüyle yapıldı.

> **Kısa cevap (tuzaklar):** Hepsi `Traps` grubunda. Zamanlamayı betikte `Tween` döngüleriyle verdim; tehlike yalnızca
> "aktif" aşamada çarpışma alanını açarak sağlanıyor. Testere ve platform `AnimatableBody2D` olduğu için hareket ederken
> oyuncuyla düzgün etkileşiyor.

---

## 5. Düşman: Bekçi Kurt

### 5.1 Görseller
Yapay zekâ ile 4 poz üretildi (Idle, Throw, Walk1, Walk2), 512x128 `wolf_enemy.png` (kare 128x128). Kozalak:
`pinecone.png` (32x32). Python ile arka plan silme ve küçültme yapıldı. Kurt, kahramandan bilerek biraz büyük.

### 5.2 Sahne (`Enemy.tscn`)
| Düğüm | Görev |
|---|---|
| `CharacterBody2D` (kök, **Traps grubunda**, Layer 2, Mask 1) | Fiziksel gövde |
| `AnimatedSprite2D` | Idle, Walk, Throw (SpriteFrames, `AtlasTexture`) |
| `CollisionShape2D` | Kapsül (r=22, h=84) |
| `LedgeCheck` (`RayCast2D`) | Önünde zemin var mı? Yoksa geri dön |
| `ThrowPoint` (`Marker2D`) | Kozalağın çıkış noktası |
| `ThrowTimer` (`Timer`) | Atış zamanlayıcısı |

### 5.3 Davranış (`Enemy.gd`)
1. **Devriye:** `speed = 70` ile yürür. Duvara çarparsa, uçurum kenarına gelirse (`LedgeCheck` zemin görmüyorsa) veya
   `patrol_distance` aşılırsa yön değiştirir.
2. **Atış:** `ThrowTimer` dolunca oyuncu `throw_range` içinde ve kurt yerdeyse atış başlar:
   dur > oyuncuya dön > 0,6 sn kızar ve titrer (uyarı) > `Projectile` oluştur > yürümeye devam.
3. **Kozalak** (`Projectile.gd`): `CharacterBody2D`, Traps grubunda; yatay `move_and_collide` ile 300 px/sn uçar, döner,
   duvara değince ya da 1,6 sn sonra yok olur.

### 5.4 Ezme (kurdun üstüne zıplama)
`player.gd` içinde `_on_collision_body_entered` başında:
```gdscript
if body.has_method("stomp") and velocity.y > 0 and global_position.y < body.global_position.y - body.stomp_height:
    body.stomp(); jump(); return
```
Yani oyuncu **aşağı düşüyorsa** ve ayakları kurdun belirli bir yüksekliğinin üstündeyse: kurt `stomp()` çağrısıyla
Traps grubundan çıkar, fiziği ve çarpışması kapanır, yassılıp solar ve `queue_free()` ile silinir. Oyuncu hasar almaz ve
otomatik küçük bir zıplama yapar. Yandan veya alttan değerse normal hasar işler.

> **Kısa cevap (düşman):** `CharacterBody2D` ile devriye gezen, `RayCast2D` ile uçurumdan dönen bir kurt yaptım. `Timer`
> ile belirli aralıkla durup uyarıyor ve kozalak (`Projectile`) fırlatıyor. Oyuncu üstüne düşerek zıplarsa `stomp()`
> çağrılıp kurt ölüyor. Hepsi `Traps` grubunda, o yüzden hasar sistemi otomatik çalışıyor.

---

## 6. Yarım kalp can sistemi

### 6.1 Kural
- 3 kalp, her biri 2 vuruşluk (toplam 6).
- **1. hasar:** yarım kalp gider; oyuncu aynı yerde devam eder, küçük bir hoplamayla geri savrulur, 1,5 sn dokunulmaz olur
  (yanıp söner).
- **2. hasar:** kalp tamamen gider; oyuncu seviyenin başına döner (1 sn dokunulmazlık). Jetonlar, skor, ezilen kurtlar
  korunur, çünkü sahne yeniden yüklenmez.
- **Tüm kalpler bitince:** skor ve canlar sıfırlanır, ana menü (`MainMenu.tscn`) yüklenir.
- **Can kalbi:** bir tam kalp (iki yarım) geri gelir, üç kalbi geçmez. Can doluysa kalp yerinde kalır.

### 6.2 `GameManager.gd` (Autoload)
```gdscript
var lives = 3; var half_hit = false; var score = 0; var level_start_score = 0
func take_hit() -> bool:
    if not half_hit: half_hit = true; return false   # ilk vuruş: sadece yarım kalp
    half_hit = false; lives -= 1                       # ikinci vuruş: tam kalp
    if lives <= 0: reset(); SceneTransition.load_scene(Level_01)
    return true                                        # true = oyuncu başa dönsün
```

### 6.3 `player.gd`
- `take_hit()` `false` dönerse: `velocity.y = -hurt_bounce` (350) ile hafif yukarı fırlat ve `start_invulnerability(1.5)`.
- `true` dönerse: `death_tween()` (küçülüp kaybol, doğma noktasında yeniden doğ) ve ardından 1 sn dokunulmazlık.
- `start_invulnerability()`: `invulnerable = true`, sprite'ın `modulate:a` değerini Tween ile 0,3 ve 1,0 arasında
  yanıp söndür, bitince `invulnerable = false` ve hâlâ değen bir tuzak varsa tekrar kontrol et.

### 6.4 Kalp göstergesi (`GameUI.gd`)
Üç kalp kodla oluşturuluyor (sağ üst köşe). Her biri koyu bir `TextureRect` ve üstünde kırmızı "dolgu" `TextureRect`:
tam kalp = tüm doku, yarım kalp = dokunun sol yarısı (genişlik yarıya inmiş), kaybedilen = gizli (arkadaki koyu kalp kalır).
Kalp resmi Kenney tilesheet'inden `AtlasTexture` ile kesildi. Güncelleme `_process` içinde `GameManager.lives` ve
`half_hit` okunarak yapılır.

### 6.5 "Restart Level" skor düzeltmesi
Sorun: menüden yeniden başlatınca sahne yeniden yükleniyor, jetonlar geri geliyor ama skor kalıyordu (sayaç şişiyordu).
Çözüm:
1. `GameManager`'a `level_start_score` ekledim.
2. `player.gd`'ye `_ready()` ekledim: her seviye açıldığında `GameManager.level_start_score = GameManager.score`.
3. `PauseMenu.gd` yeniden başlatırken `GameManager.score = GameManager.level_start_score` yapar (ve `heal()` ile canları yeniler).

> **Kısa cevap (can):** `GameManager` autoload'unda `take_hit()` fonksiyonu var; ilk çağrıda yarım kalp, ikincide tam kalp
> düşürüyor. Oyuncu betiği dönüş değerine göre ya hoplayıp devam ediyor ya da başa dönüyor. Sahne yeniden yüklenmediği
> için jetonlar korunuyor. Kalpler kodla çizilen `TextureRect`'lerle gösteriliyor.

### 6.6 Can kalbi (`Heart.tscn`)
Jetonla aynı fikir: `Area2D`, yukarı-aşağı süzülür (`sin` ile `position.y`).
Görseli Kenney tilesheet'inden kesilmiş bir kalptir.
Oyuncu değince `GameManager.add_life()` çağrılır:
- Mevcut yarım sayısı iki artar, en fazla 6 (3 tam kalp).
- Zaten 6 ise fonksiyon `false` döner ve kalp silinmez.
- `true` ise kalp sesi çalar, küçülür ve yok olur.

Level_02'de kalp üst geçidin altındaki köşede (4440, 390), Level_03'te son çukurun ardındaki düzlükte (5472, 390).

> **Kısa cevap (kalp):** Jeton prefab'ı gibi bir `Area2D`. `add_life()` iki yarım hak ekler ve üç kalple sınırlar. Dolu canla üzerine gelince kalp durur.

---

## 7. Hareketli arka plan

### 7.1 Ortak betik: `BackgroundDrift.gd`
```gdscript
extends ParallaxLayer
@export var drift_speed = 20.0     # px/sn sola
@export var spin_speed = 0.0       # rad/sn dönme
func _process(delta):
    motion_offset.x -= drift_speed * delta
    if spin_speed != 0.0: for child in get_children(): child.rotation += spin_speed * delta
```
Katmanda **Motion > Mirroring** (ör. 1600) ayarlı olmalı; böylece kayarken görüntü kesintisiz tekrar eder.

### 7.2 Level_01: bulutlar ve kuşlar
- `Clouds` katmanı: `BackgroundDrift` betikli `ParallaxLayer` (motion scale 0.25, mirroring 1600, drift 12). İçinde 3 bulut grubu
  (her biri üç `CloudTexture.png` sprite'ı).
- `Birds` katmanı (motion scale 0.4, mirroring 1900, drift 45): 3 `AnimatedSprite2D`. Kuş görseli `bird.png`
  (22x5, iki kare: kanat yukarı, kanat aşağı; PIL ile çizildi). `SpriteFrames` animasyonu `fly`, 4 FPS.

### 7.3 Level_02: kum tozu
`CPUParticles2D`: dikdörtgen yayma alanı, yatay hızla sağdan sola, bulut dokusu, bal rengi, yarı saydam. (Daha önce eklenmiş
olan yuvarlanan çalı katmanı isteğin üzerine kaldırıldı.)

### 7.4 Level_03: sis ve yapraklar
- Sis: `Fog` katmanı (`BackgroundDrift`, yavaş akan, yarı saydam bulut sprite'ları).
- Yapraklar: `Leaves` (`CPUParticles2D`) yukarıdan aşağı süzülür, `leaf.png` (10x10, PIL ile çizildi), açısal hız ile döner,
  renk için `color_initial_ramp` (turuncu, kırmızı, sarı arası rastgele).

> **Kısa cevap:** `ParallaxLayer` kendi kendine kayması için küçük bir betik yazdım (`motion_offset` her karede azalıyor,
> `motion_mirroring` ile sürekli tekrar ediyor). Kuşlar `AnimatedSprite2D`, toz ve yapraklar `CPUParticles2D`.

---

## 8. Videolar ve bitiş kapısı

### 8.1 Video üretimi ve çevirme
1. Cursor'ın video üretme aracıyla 6 sn'lik klip ürettim (MP4). Level_03 bitişi için prompt: tilki sonbahar ormanında
   yuvasına koşar, sevinçle zıplar, kapıdan girer; referans olarak `bg_level3_autumn.jpg` ve tilki spritesheet'i verildi.
2. Godot sadece **Ogg Theora (.ogv)** oynatıyor. ffmpeg ile çevirdim: video `libtheora` (`-q:v 8`), ses `libvorbis` (`-q:a 4`).
3. Dosyayı `Assets/Video/level3_ending.ogv` olarak kaydettim (848x480, 24 fps).

### 8.2 Video sahnesi
`Level3EndVideo.tscn`: `CanvasLayer` (layer 100, `process_mode = Always`) > siyah `ColorRect` + `VideoStreamPlayer`
(`autoplay`, `expand`, tam ekran). Betik `LevelEndVideo.gd`: video bitince veya Space/Enter ile atlanınca `finished` sinyali verir.

### 8.3 Kapıya bağlama
Seviyede `LevelFinishDoor` düğümünü seç, Inspector'da **End Video** alanına `Level3EndVideo.tscn` sürükle.
`LevelFinishDoor.gd`: oyuncu girince oyunu duraklatır, videoyu ekler, bitmesini bekler (`await video.finished`), sonra
sonraki sahneyi yükler. Level_03'ün sonraki sahnesi yok; bu durumda `GameManager.reset()` ile ana menüye döner.

---

## 9. Duraklatma menüsü ve girişler

- `PauseMenu.tscn` bir **Autoload** (Project Settings > Globals). `process_mode` = Always (oyun duruyorken de çalışsın).
- `Esc` (`ui_cancel`) menüyü açar/kapar; `get_tree().paused` ile oyun durur.
- Butonlar: Resume, Restart Level (canları yeniler, skoru seviye başındaki değere döndürür), Quit.
- Menü ve hikâye sahnelerinde Esc yok sayılır; yoksa slaytın üstüne duraklatma menüsü açılırdı.

---

## 10. Başlangıç menüsü ve hikâye

### 10.1 Menü
1. `MainMenu.tscn`: tam ekran `TextureRect` (`menu_background.jpg`), ortada koyu bir kart, başlık ve iki düğme (Oyna, Çık).
2. Yazı tipi `Nunito-Regular.ttf`. Star Choco'da Ü, Ç, Ğ, İ, Ş, Ö yoktu; Godot eksik harfi başka bir kalınlıktan tamamlayınca yazı kalın-ince karışıyordu. Nunito'da Türkçe harflerin hepsi var ve tek kalınlık (Regular, 400) kullanıldı. Kenar çizgisi kapalı.
3. `MainMenu.gd`: sahne açılınca menü müziği döner (`volume_db = -10`). Oyna tıklanınca hikâye sahnesi yüklenir.
4. **Project Settings > Application > Run > Main Scene** = `MainMenu.tscn`.

### 10.2 Hikâye slaytları
`StoryIntro.tscn` dört slayt gösterir. Her slaytın kendi arka planı ve kısa sesi var:
1. Gökyüzü + Kızıl'ın tanıtımı. Tilki `TextureRect` olarak görünür (`fox_character.png` ilk karesi, filtre Nearest).
2. Çöl + fırtına. Rüzgâr sesi alçak ve yumuşak.
3. Sonbahar + yolun tehlikeleri.
4. Kontroller.

Kaydırma: sağ ok, D, Boşluk, Enter veya tıklama ileri; sol ok veya A geri. Son slaytta ileri, Level_01'i açar. Esc bütün hikâyeyi atlar.
Menü müziği hikâye boyunca kısılır (`-18` dB).

> **Kısa cevap:** Ana sahne menü. Oyna, dört slaytlık hikâyeyi açar; her slaytın arka planı ve sesi o diyara uyar. İlk slaytta tilki görünür. Yazı tipi Nunito, çünkü Star Choco Türkçe harfleri çizemiyordu.

---

## 11. Müzik ve kısa sesler

Sesler hazır bir şarkıdan kesilmedi. Python (numpy) ile sakin tonlar ve kısa efektler üretildi, ffmpeg ile Ogg Vorbis veya wav olarak kaydedildi.

| Ses | Ne zaman? |
|---|---|
| `menu_music.ogg` | Menü ve hikâye, döngülü |
| `level1/2/3_music.ogg` | İlgili bölüm açılınca, `-16` dB, döngülü. Menü müziği durur |
| `fox_yip.wav` | Tilki yerdeyken 11–18 sn'de bir |
| `wolf_notice.wav` | Kurt, oyuncu 220 px yaklaşınca bir kez |
| `pinecone_throw.wav` | Kozalak fırlarken |
| `trap_rise.wav` | Diken veya alev açılırken, yalnızca oyuncu 300 px yakındaysa |
| `heart_pickup.wav` | Kalp alınca |
| `bird_chirp` / `wind_gust` / `leaf_rustle` | 10–18 sn arayla, sırayla Seviye 1, 2 ve 3 |

`AudioManager` autoload'unda ayrı çalarlar var: menü, bölüm müziği, kısa ipucu, ortam. Kısa sesler aynı anda üst üste binmesin diye aralarında 320 ms boşluk var. Ortam sesi ayrı çalarda olduğu için bir ipucu sesini kesmez.
Kurtun ilk haber sesi `force` ile çalar; hemen önce bir tuzak sesi onu yutmasın diye.

Her seviyeye boş bir `Ambience` düğümü ekledim; betik `LevelAmbience.gd` sahne adına bakıp doğru sesi seçer.

> **Kısa cevap:** Müzik ve efektleri kodla ürettim. `AudioManager` hangisinin ne zaman çalacağına karar verir. Tuzak sesi uzaktan gelmez; oyuncu 300 piksel yaklaşınca duyulur.

---

## 12. Test listesi (sunumda gösterebileceğin)

1. Oyun menüyle açılır, müzik döner. Oyna, dört slaytı gösterir; sağ/sol ok kaydırır, ilk slaytta Kızıl görünür.
2. İlk hasarda yarım kalp gider, bölüm başına dönmezsin; 1,5 sn yanıp sönersin.
3. İkinci hasarda kalp gider, başa dönersin, jetonlar yerinde kalır.
4. Üç kalp bitince ana menüye dönülür, skor sıfır.
5. Can kalbi bir tam kalp verir. Can doluyken üzerine gelince durur.
6. Kurdun üstüne zıpla: ölür, can kaybetmezsin. Yandan değersen hasar alırsın. İlk yaklaşmada kurt sesi bir kez gelir.
7. Level_02 yüzeyi turuncu-sarı kumdur, altı eski topraktır. Sonda alçak ve yüksek yol, kalp köşede, üçüncü kurt kapıdan önce.
8. Diken ve alev sesi yalnızca yakındayken gelir.
9. Level_01'de tabela, dikenden önce görünür.
10. Esc > Restart Level: skor seviyeye girdiğin değere döner. Menüde ve hikâyede Esc oyunu duraklatmaz.
11. Level_03 kapısında bitiş videosu oynar, bitince ana menü yüklenir.

---

## 13. Sık sorulabilecek sorular (kısa)

- **Karoları nasıl çizdin?** TileSet kurup `TileMapLayer`'a boyadım; koordinatları betikle de yazdım. Sonuç aynı veri.
- **Çarpışmayı nasıl verdin?** TileSet > Physics Layer 0 ve her karoya poligon çizdim; platformlara One Way.
- **Tuzaklar nasıl öldürüyor?** Traps grubundaki cisme oyuncunun `Collision` Area2D'si girince `body_entered` tetiklenir.
- **Animasyonları nasıl yaptın?** Karakter ve kurt için `AnimatedSprite2D` + `SpriteFrames`; tuzaklar ve efektler için `Tween`.
- **Hangi kısımlar yapay zekâ?** Tilki, kurt, kozalak, tilesheet, arka planlar ve videolar yapay zekâ ile üretildi; kuş ve
  yaprak elle (PIL ile kodla) çizildi; kodun yazımında Cursor yardım etti.
- **Neden `AnimatableBody2D`?** Hareket eden platform ve testere oyuncuyu doğru itip taşısın diye.
- **Neden sahne yeniden yüklenmiyor?** Böylece 2. hasarda jetonlar ve ezilen kurtlar olduğu gibi kalıyor.
- **Yazı neden tek font?** Menü ve hikâyede Nunito Regular var. Star Choco Türkçe harfleri içermediği için Godot başka kalınlık kullanıyordu.
- **Kum neden ayrı dosya?** Seviye 1 aynı Kenney sayfasını kullanıyor. Sayfayı boyasaydım birinci bölüm de değişirdi.
- **Tuzak sesi neden her yerde duyulmuyor?** `play_trap_cue` oyuncu 300 pikselden uzaksa sesi çalmaz.
