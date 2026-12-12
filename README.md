# Kafka Market Signals — Piyasa Veri Akışı

Apache Kafka, Python, Supabase (PostgreSQL) ve Grafana kullanılarak geliştirilen, öğrenme amaçlı bir veri mühendisliği projesidir. Yahoo Finance üzerinden QQQ ve VIX endeksinin günlük ve bir dakikalık OHLCV (açılış, en yüksek, en düşük, kapanış ve hacim) verileri toplanır.

```mermaid
flowchart LR
    Y[Yahoo Finance] --> P[Python üreticileri] --> K[Apache Kafka]
    K --> C[Python tüketicileri] --> D[(PostgreSQL)] --> G[Grafana]
    K --> U[Kafka UI]
    K -. planlanan .-> F[Apache Flink]
```

## Projenin durumu

- Katman 1: Veri toplama, depolama, eksik veri kurtarma ve veri kalitesi kontrolleri asıl ortamda gerçekleştirildi.
- Katman 1.5: Kafka UI, kimlik doğrulamalı uzaktan erişim, Grafana ve Market Overview dashboard'u oluşturuldu; son bakım kontrolleri devam ediyor.
- Katman 1.6: Apache Flink planlandı, henüz kurulmadı.
- Katman 2–7: Özellik mühendisliği, sinyaller, geriye dönük test, gerçek zamanlı analiz, görselleştirme ve uyarılar planlanıyor.

## Dokümantasyon

| Bölüm | İçerik |
|---|---|
| [Kurulum](docs/01-setup.md) | VPS, Docker, Kafka ve topic'ler |
| [Veri akışı](docs/02-pipeline.md) | Toplama, depolama, zamanlama ve kurtarma |
| [İzleme ve güvenlik](docs/03-monitoring-security.md) | Kafka UI, Grafana ve herkese açık repo güvenliği |
| [Python](docs/python/README.md) | Producer, consumer ve gösterge örnekleri |
| [SQL](docs/sql/README.md) | Şema, roller, kalite kontrolleri ve dashboard sorguları |

Bu herkese açık repository, mimarinin ve örnek kodların hassas bilgilerden arındırılmış yeniden oluşturulmuş bir sürümüdür; çalışan kaynak kodun birebir kopyası değildir. Örnekler canlı ortamda entegrasyon testinden geçirilmemiştir. Yahoo Finance verileri gecikebilir, eksik olabilir veya sonradan değişebilir; işlem gerçekleştirmeye uygun profesyonel bir veri akışı değildir. Gerçek bağlantı adresleri ve kimlik bilgileri yayımlanmamıştır.
