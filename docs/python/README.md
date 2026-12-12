# Python referans örnekleri

Bu dosyalar öğrenme amacıyla yeniden oluşturulmuş örneklerdir; çalışan v1.15 kodunun birebir kopyası değildir. Producer/consumer veri sözleşmesini açıklamak için hazırlanmıştır. Önce izole bir test ortamında çalıştırılmalıdır.

- `producer.py`: Yahoo Finance üzerinden günlük veya dakikalık bar verilerini alır ve anahtarlı JSON olaylarını yayımlar.
- `consumer.py`: mesajları doğrular, offset commit işleminden önce idempotent UPSERT ile saklar. Geçersiz mesajlar sessizce atlanmak yerine işlemeyi durdurur; asıl ortamda ayrıca dead-letter akışı bulunur.
- `features.py`: toplu gösterge hesaplama prototipidir; henüz çalışan veri akışına dahil değildir.

Python 3.12 kullanın ve bağımlılıkları `pip install -r docs/python/requirements.txt` ile kurun. Ortamı `.env.example` üzerinden yapılandırın (değerleri kendiniz yükleyin/export edin; betikler dotenv'i otomatik yüklemez). SQL örnekleriyle tabloları ve rolleri, ardından Kafka topic'lerini oluşturun. Consumer ve producer'ı ayrı terminallerde çalıştırın. `python docs/python/producer.py 1d` veya `python docs/python/producer.py 1m` komutunu kullanın.

Dakikalık veri alma işlemi tek seferliktir, asıl zamanlayıcı değildir. Bar'ın tamamlanması için ihtiyatlı bir kural olarak son iki dakika dışlanır. Günlük veri alımında New York takvimine göre içinde bulunulan gün dışlanır. Piyasa takvimi, kurtarma, dead-letter teslimatı ve üretim ortamı hazırlık kontrolleri bu örneklerde bilinçli olarak yeniden oluşturulmamıştır.
