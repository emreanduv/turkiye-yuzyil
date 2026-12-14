// Mr. Anduv! 1923 tasarım belirteçleri — araclar/belirtec.py tarafından üretildi, elle düzenlemeyin.
using UnityEngine;

namespace MrAnduv.Tasarim
{
    public static class Anduv1923
    {
        public enum Tema { Gece, Gun }
        /// <summary>Sayfa ve ekran arka planı. Gece: Pardus yüzyıl duvar kağıdının en koyu laciverti.</summary>
        public static Color Zemin(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(14, 20, 40, 255) : new Color32(244, 245, 248, 255);
        /// <summary>Kartlar, tablolar, FM2010 tarzı içerik panelleri.</summary>
        public static Color Panel(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(24, 34, 65, 255) : new Color32(255, 255, 255, 255);
        /// <summary>Tablo başlık satırları, seçili satır, sekme çubuğu zemini.</summary>
        public static Color PanelUst(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(34, 48, 90, 255) : new Color32(232, 235, 242, 255);
        /// <summary>Panel kenarları ve satır ayırıcıları (dekoratif; metin taşımaz).</summary>
        public static Color Cizgi(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(46, 63, 114, 255) : new Color32(205, 211, 224, 255);
        /// <summary>Kimlik rengi — kaynak duvar kağıdının gece laciverti. Büyük alanlar, kapaklar, saat kadranı zemini. Üstünde metin: murekkep-ters.</summary>
        public static Color Lacivert(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(30, 42, 79, 255) : new Color32(30, 42, 79, 255);
        /// <summary>Kimlik rengi — Türk bayrağının resmî kırmızısı (#E30A17). Birincil buton, canlı skor, aktif sekme çizgisi, hilal-yıldız. Üstünde metin: al-ustu.</summary>
        public static Color Al(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(227, 10, 23, 255) : new Color32(200, 16, 46, 255);
        /// <summary>Al ve bordo dolguların üstündeki metin ve ikon.</summary>
        public static Color AlUstu(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(255, 255, 255, 255) : new Color32(255, 255, 255, 255);
        /// <summary>Kırmızı METİN (yenilgi, hata, kırmızı kart) panel üstünde; gece 5.6:1, gün 5.9:1.</summary>
        public static Color AlMetin(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(255, 107, 107, 255) : new Color32(200, 16, 46, 255);
        /// <summary>Kimlik rengi — haritanın gölge tonu. Başlık bantları, ikincil vurgu dolguları; üstünde al-ustu (7.7:1).</summary>
        public static Color Bordo(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(161, 30, 47, 255) : new Color32(161, 30, 47, 255);
        /// <summary>Pardus ikonlarının gök mavisi. Bağlantılar, seçili durum, odak halkası, bilgi; panel üstünde metin olarak 6.1:1 / 4.6:1.</summary>
        public static Color Gok(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(39, 175, 217, 255) : new Color32(15, 127, 166, 255);
        /// <summary>Yıldız ve 1923 imzası vurgusu, kupa, uyarı. Gece metin 10.3:1; gün metin 5.1:1. Dolgu olarak kullanıldığında üstüne lacivert-metin.</summary>
        public static Color Altin(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(255, 204, 0, 255) : new Color32(138, 106, 0, 255);
        /// <summary>Galibiyet, başarı, yükselen değer (Borsa). Kırmızıdan açıklık farkıyla da ayrılır; yalnız renge güvenme, ok/işaret ekle.</summary>
        public static Color Yesil(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(60, 199, 155, 255) : new Color32(30, 127, 98, 255);
        /// <summary>Ana metin; zemin/panel/panel-ust üstünde ≥11:1.</summary>
        public static Color Murekkep(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(242, 244, 248, 255) : new Color32(18, 26, 51, 255);
        /// <summary>İkincil metin, etiketler, tablo başlıkları; panel ve panel-ust üstünde ≥6:1.</summary>
        public static Color MurekkepSoluk(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(169, 179, 204, 255) : new Color32(74, 85, 115, 255);
        /// <summary>Lacivert dolgu üstündeki metin (her iki temada).</summary>
        public static Color MurekkepTers(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(255, 255, 255, 255) : new Color32(255, 255, 255, 255);
        /// <summary>Altın ve gök dolgularının üstündeki metin (11.4:1 / 7.2:1).</summary>
        public static Color LacivertMetin(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32(18, 26, 51, 255) : new Color32(18, 26, 51, 255);
        public const float Bosluk1 = 4f;
        public const float Bosluk2 = 8f;
        public const float Bosluk3 = 12f;
        public const float Bosluk4 = 16f;
        public const float Bosluk6 = 24f;
        public const float Bosluk8 = 32f;
        public const float KoseK = 4f;
        public const float KoseO = 8f;
        public const float KoseB = 16f;
    }
}
