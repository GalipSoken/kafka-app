# SQL örnekleri

Test amaçlı bir PostgreSQL/Supabase projesinde veritabanı yöneticisi olarak `01-schema.sql` dosyasını çalıştırın; ardından `02-roles.sql` ile kısıtlı giriş rollerini yapılandırın. Şifreleri güvenli bir yönetim kanalıyla belirleyin; Git'e eklenen SQL dosyalarında tutmayın. `03-grafana.sql`, Grafana panellerine ayrı ayrı yapıştırılacak sorguları içerir (makroları PostgreSQL değil Grafana genişletir). `04-quality.sql` tanılama sorgularını, `05-features-preview.sql` ise isteğe bağlı, henüz devreye alınmamış analitik örnekleri içerir.

Şema asıl veri akışı sözleşmesine dayanır; canlı ortamın veritabanı dökümü veya doğrulanmış bir migration değildir. Mevcut tabloların tanımları karşılaştırılmadan ve yedek alınmadan üzerine yazılmamalıdır.
