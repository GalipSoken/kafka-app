# 02 — Veri toplama ve işleme akışı

## Toplama ve depolama

1. QQQ ve ^VIX OHLCV verileri yfinance ile alınır. Fiyat düzeltme ayarları açıkça belirlenir; dakikalık veriler UTC zaman damgasıyla saklanır.
2. Ticker anahtarlı JSON mesajları günlük ve dakikalık Kafka topic'lerine gönderilir. Periyot, kaynak, olay kimliği ve yükleme zamanı eklenir.
3. Günlük toplama son seansları tekrar kapsayarak düzeltmeleri yakalar; dakikalık toplama düzenli aralıklarla çalışır ve kurtarma sırasında yakın geçmişi yeniden işler.
4. Consumer'lar olayları doğrular, PostgreSQL'e UPSERT ile yazar ve ardından Kafka offset'lerini commit eder. Veritabanı hatasında saklanmamış olaylar onaylanmaz.
5. `(date,ticker)` ve `(timestamp,ticker)` birincil anahtarları kullanılır. Eski yükleme zamanına sahip güncellemelerin yeni kayıtları ezmesi önlenir.
6. Hatalı mesajlar kısıtlı bir dead-letter topic'ine yönlendirilir; teslim doğrulandıktan sonra onaylanır. Hassas bilgiler loglanmaz.

## Zamanlama ve kurtarma

- Günlük artımlı toplama: günde iki zamanlanmış çalışma; asıl tasarımda Europe/Istanbul saat diliminde 02:00 ve 06:00.
- Dakikalık toplama: 60 saniyede bir sorgulayan sürekli servis, yakın geçmişin kurtarılması ve bar'ın tamamlanması için küçük bir gecikme.
- Piyasa takvimi: QQQ için NASDAQ, VIX için uygun CBOE takvimi; istisnai seanslar ayrıca yönetilir.
- Eksik kayıt tespiti: beklenen seans gözlemleri saklanan kayıtlarla karşılaştırılır, eksik aralıklar yeniden alınır.
- Kalite kontrolleri: eksik gözlemler, OHLC tutarlılığı, benzersizlik ve kaynakla karşılaştırma.
- Sağlık kontrolleri: broker ve veritabanı erişimi, consumer lag, konteyner yeniden başlatmaları ve zamanlanmış görevlerin durumu.
- Çakışan kurtarma görevleri kilitle sıraya alınır; kalıcı systemd timer'ları kaçırılan çalışmaları telafi eder.

## Güvenilirlik ve sınırlamalar

Asıl ortamda replay ve idempotent depolama doğrulanmıştır. Kafka'dan veritabanına teslimat en az bir kez (at-least-once) ve idempotent yazma esasına dayanır; dağıtık bir exactly-once işlemi değildir. Yahoo verilerinde gecikme ve düzeltme mümkündür. Kafka retention ve veritabanı yedekleri ayrı konulardır. Herkese açık Python örnekleri temel akışı gösterir; tam zamanlayıcı, piyasa takvimi motoru ve kurtarma servisini içermez.

Sıradaki aşama: Flink altyapısı, stateful göstergeler ve event-time işleme. Uzun pencereli göstergeler başlatılırken Kafka retention süresini aşan geçmiş veriler PostgreSQL'den yüklenmelidir.
