# 01 — Apache Kafka kurulumu

## Kurulum sırası

1. Ubuntu VPS oluşturulur; SSH anahtarıyla erişim, güncellemeler, güvenlik duvarı ve küçük bir swap alanı yapılandırılır.
2. Docker Engine ve Docker Compose kurulur. Konteyner yönetimi için Portainer isteğe bağlıdır.
3. Tek broker/controller içeren KRaft modunda Kafka kurulur (ZooKeeper gerekmez). Asıl ortamda Apache Kafka 4.2.2 kullanılmıştır.
4. Özel Docker ağı, kalıcı Kafka veri volume'ü, dahili advertised listener ve kaynak limitleri yapılandırılır. Broker internete doğrudan açılmaz.
5. Retention ayarlanır (asıl tasarımda yedi gün ve partition başına yaklaşık 1 GiB); disk kullanımı izlenir. Retention tarihsel arşiv yerine geçmez.
6. Kafka UI yalnızca loopback adresine bağlanır ve kimlik doğrulama etkinleştirilir.
7. Topic'ler oluşturulur; piyasa verisi bağlanmadan önce mesaj üretme ve tüketme testleri yapılır.
8. Python producer ve consumer servisleri özel ağda çalıştırılır; PostgreSQL bağlantısında TLS ve kısıtlı yetkiler kullanılır.
9. Topic offset'leri, consumer lag, veritabanına yazma ve yeniden başlatma davranışı doğrulanır.

## Topic'ler

| Topic | Amaç | Durum |
|---|---|---|
| market.prices.daily | Günlük OHLCV | Aktif |
| market.prices.minute | Bir dakikalık OHLCV | Aktif |
| market.errors | Geçersiz kayıtlar / dead-letter olayları | Aktif tasarım |
| market.features.daily | Hesaplanan göstergeler | Ayrıldı |
| market.signals.daily | Strateji çıktıları | Ayrıldı |

Asıl tek broker'lı tasarımda piyasa topic'leri için iki partition ve replication factor 1 kullanılmıştır. Bu yapı broker düzeyinde yüksek erişilebilirlik sağlamaz. Her ticker için partition sırasını korumak amacıyla mesaj anahtarı olarak ticker kullanılır; olay zamanı sırası için geciken kayıtlar ayrıca yönetilmelidir.

## Doğrulama

- Uygulama konteynerleri dahili listener üzerinden broker'a erişebilir.
- Topic'ler mevcuttur ve producer teslim onayı alınır.
- Consumer'lar offset commit işleminden önce kayıtları kalıcı olarak saklar.
- Konteynerler yeniden başlatıldığında toparlanır ve Kafka verileri korunur.

Bu belge kurulum özetidir; özel Compose yapılandırmasının kopyası değildir. Resmî kaynak: https://kafka.apache.org/documentation/
