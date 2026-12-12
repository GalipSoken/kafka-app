# 03 — İzleme ve güvenlik

## Erişim

- Kafka UI ile topic, partition, mesaj ve consumer group'lar izlenir.
- Grafana ile salt okunur PostgreSQL sorguları ve finansal görselleştirmeler kullanılır.
- Yönetim HTTP servisleri loopback adresine bağlanır; tünel veya reverse proxy üzerinden kimlik doğrulamalı HTTPS erişimi sağlanır. Ek katman olarak uygulama kimlik doğrulaması kullanılır.
- SSH erişimi yetkili anahtarlarla sınırlandırılır; broker ve veritabanı uç noktaları mümkün olduğunca özel tutulur.
- Yazma ve okuma rolleri ayrılır; satır düzeyinde güvenlik (RLS) etkinleştirilir ve uzak PostgreSQL bağlantılarında TLS kullanılır.
- Kimlik bilgileri ortam değişkenlerinde veya bağlanan secret dosyalarında tutulur; gerçek `.env` dosyaları, token'lar, sunucu adları, IP adresleri, tünel kimlikleri ve özel anahtarlar Git'e eklenmez.
- Kaynak kod ve veritabanı ayrı yedeklenir; herkese açık yedeklere kimlik bilgileri eklenmez, açığa çıkan sırlar yenilenir.

## Market Overview dashboard'u

Asıl dashboard on panel içerir: VIX ve QQQ son fiyatları, her ikisinin günlük değişimleri, günlük fiyat geçmişleri, dakikalık fiyat geçmişleri, günlük değişim karşılaştırması ve QQQ işlem hacmi. Günlük grafikler 90 günlük dashboard aralığını, dakikalık grafikler 24 saatlik relative time ayarını kullanır. Panel zaman ayarlarının çalışması için dashboard aralığı mutlak değil göreli olmalıdır. Saat dilimi: Europe/Istanbul; yenileme: bir dakika.

[Grafana sorgularına](sql/03-grafana.sql) bakılabilir. Salt okunur veri kaynağı, Stat değerleri için Table ve zaman serileri için Time series formatı kullanılır. JSON dışa aktarımları altyapı kimlikleri içerebileceğinden asıl dashboard burada yayımlanmamıştır.

Technical Analysis, Risk & Volatility ve Cross Asset Analysis planlanmaktadır. Flink kurulumu veya ileri dashboard'lar tamamlanmış olarak gösterilmemektedir.
