# 🦊 Tilkinin Üç Diyarı

**Tilkinin Üç Diyarı**, boynunda kırmızı atkı taşıyan küçük ve çevik bir tilki olan **Kızıl**'ın, kış gelmeden önce sonbahar ormanındaki yuvasına dönmeye çalıştığı 2D pixel art bir platform oyunudur.

Bu proje, **İstanbul Medipol Üniversitesi – Görsel İletişim Tasarımı** bölümü **Oyun Programlama** dersi kapsamında **Godot 4.7** ile geliştirilmiştir.

---

## 🎮 Oynanış

Kızıl, fırtınada yolunu kaybettikten sonra üç farklı diyara (Gökyüzü Ovaları, Çöl ve Sonbahar Ormanı) savrulur. Her seviyenin amacı, tuzaklardan ve düşmanlardan kaçarak bölüm sonundaki kapıya ulaşmaktır.

* **Ana Mekanikler:** Koşma, zıplama, çift zıplama ve düşmanların üstüne zıplayarak (stomp) onları alt etme.
* **Engeller ve Tuzaklar:** Ritimli/uyarılı zemin dikenleri, hareketli testereler, yatay hareket eden platformlar ve alev tuzakları.
* **Düşmanlar:** Kozalak fırlatan Bekçi Kurtlar.
* **Can ve Ödül Sistemi:** Yarım kalp hasar destekli 3 kalplik can sistemi, haritada toplanabilir iyileşme kalpleri ve skor kazandıran jetonlar (Level 3'te çift zıplama isteyen bonus rota dahil).

---

## 🕹️ Kontroller

| Eylem | Tuş |
| :--- | :--- |
| **Hareket** | `A` / `D` veya `Sol` / `Sağ Ok` |
| **Zıplama / Çift Zıplama** | `Boşluk` veya `W` (havada tekrar bas) |
| **Duraklatma Menüsü** | `Esc` |
| **Hikâye / Video Geçme** | `Enter` veya `Boşluk` (`Esc` ile atlama) |

---

## ✨ Özellikler

* **Başlangıç Menüsü ve Hikâye Anlatımı:** Oyuna başlarken 4 kartlık görsel hikâye akışı.
* **3 Farklı Diyar ve Seviye:** Gökyüzü Ovaları (`Level_01`), Çöl (`Level_02`) ve Sonbahar Ormanı (`Level_03`).
* **Geçiş ve Final Videoları:** Seviye 2→3 arası geçiş videosu ve Seviye 3 sonunda Kızıl'ın evine ulaştığı final animasyonu.
* **Özel Pixel Art ve Atmosfer:** `ParallaxBackground` katmanları, düşen sonbahar yaprakları ve çarpışmasız dekor katmanları.

---

## 📸 Ekran Görüntüleri

<img width="569" height="316" alt="Screenshot 2026-12-27 at 4 32 09 PM" src="https://github.com/user-attachments/assets/5ffd33a7-f856-419d-8416-514d36f35a2d" />
<img width="568" height="318" alt="Screenshot 2026-12-27 at 4 31 40 PM" src="https://github.com/user-attachments/assets/a871c8fe-87c9-476e-92d0-237a2032209f" />
<img width="570" height="318" alt="Screenshot 2026-12-27 at 4 31 13 PM" src="https://github.com/user-attachments/assets/8d4ff6ef-24ee-4fcd-8e60-bdeaca3cfd62" />
<img width="570" height="319" alt="Screenshot 2026-12-27 at 4 29 49 PM" src="https://github.com/user-attachments/assets/6b3dba94-f0b4-4f32-8406-a3efd2eca5c1" />
<img width="571" height="322" alt="Screenshot 2026-12-27 at 4 29 33 PM" src="https://github.com/user-attachments/assets/4ed692cd-1568-4bad-a1fc-df8e88b84e97" />


---

## 🛠️ Kurulum ve Çalıştırma

1. **Godot Engine 4.7** sürümünü indirin ve kurun.
2. Bu depoyu bilgisayarınıza klonlayın veya ZIP olarak indirip çıkarın:
   ```bash
   git clone https://github.com/feruzaannaberdi-blip/tilkinin-uc-diyari.git
