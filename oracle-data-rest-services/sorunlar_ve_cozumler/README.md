1. ORDS Kurulumunda (install) Türkçe Karakter / BAS-C Hatası —  ORDS Kurulumunda Türkçe Karakter (`BAS-C`) Hatası ve Çözümü

## Sorun

Türkçe Windows ortamında Java, arka planda `basic` bağlantı tipini büyük harfe çevirirken Türkçe karakter kuralı gereği `BASİC` (CMD çıktısında `BAS-C`) olarak dönüştürür. ORDS tarafında beklenen enum değeri `BASIC` olduğu için eşleşme sağlanamaz ve kurulum yarıda kesilir.

Yönetici olarak açılan CMD penceresinde aşağıdaki adımlar izlendiğinde hata tetiklenir:

```bat
cd C:\oracle\ords_25.1
"C:\Program Files\Java\jdk-17\bin\java" -jar ords.war install
```

Kurulum ekranında `1` seçilip `localhost` (varsayılan), port `1521` ve database service name `test` girilerek onaylandığında bir sonraki aşamaya geçilmez ve şu hata alınır:

```text
No enum constant oracle.dbtools.common.config.db.DatabaseURL.ConnectionType.BAS-C
```

## Çözüm

### Yöntem 1: Kurulumu İngilizce Dil Parametresiyle Çalıştırma

Java sürecini İngilizce (`en_US`) locale ayarlarıyla başlatarak kurulumu sorunsuz şekilde tamamlayabilirsiniz:

```bat
cd C:\oracle\ords_25.1
"C:\Program Files\Java\jdk-17\bin\java" -Duser.language=en -Duser.country=US -jar ords.war install
```

### Yöntem 2: Oturumluk Ortam Değişkeni Tanımlama

Her komutta dil parametresini tekrar yazmamak için kurulum öncesinde CMD oturumunda aşağıdaki değişkeni tanımlayabilir (veya Windows Ortam Değişkenlerine ekleyebilirsiniz):

```bat
set _JAVA_OPTIONS=-Duser.language=en -Duser.country=US
```
2. ORDS Başlatırken (serve) HTTP 500 ve INVALID Pool Hatası — README.mdMarkdown# ORDS `serve` Sırasında HTTP 500 ve Havuz (`INVALID`) Sorunu

## Sorun

ORDS `serve` komutuyla başlatılırken Java yeniden Türkçe sistem diliyle açıldığı için `IN` ve `BASIC` değerlerini bozar (`¦N`, `BAS¦C`). Bunun sonucunda veritabanı bağlantı havuzu (pool) `INVALID` durumunda kalır ve tarayıcı üzerinden erişim sağlandığında **HTTP 500** hatası alınır.

## Çözüm

### Yöntem 1: İngilizce Dil Parametresiyle Başlatma

ORDS servisini başlatırken Java'ya İngilizce locale parametrelerini verin:

```bat
cd C:\oracle\ords_25.1
start "" java -Duser.language=en -Duser.country=US -jar ords.war serve
```

### Yöntem 2: Sistem Genelinde Kalıcı Çözüm

Her yeni CMD penceresinde aynı parametreleri tekrar girmemek için **Yönetici olarak çalıştırılan CMD** ekranında şu komutu tek seferlik çalıştırın:

```bat
setx /M _JAVA_OPTIONS "-Duser.language=en -Duser.country=US"
```

Komut çalıştıktan sonra CMD penceresini kapatıp yeniden açtığınızda ayar kalıcı olarak devreye girer.
3. ORDS 571 Hatası (1521 Portu Listener ve Veritabanı Bağlantı Sorunu) — README.mdMarkdown# ORDS 571 Hatası: 1521 Portunda Listener Bulunamaması ve Bağlantı Sorunu

## Sorun

Bilgisayar yeniden başlatıldığında ORDS, **571 hatası** vererek `1521` portu üzerinde çalışan bir listener bulunamadığını bildirir ve Oracle Database'e bağlanamaz.

## Çözüm Adımları

### 1. `pool.xml` Port Yapılandırmasını Kontrol Etme

`C:\oracle\ords_25.1\databases\default\pool.xml` dosyasını açarak `db.port` değerinin `1521` olduğundan emin olun.

### 2. Windows Listener Hizmetini Kontrol Etme

`services.msc` (Windows Hizmetleri) ekranında **`OracleOraDB19Home1TNSListener`** servisinin çalışıp çalışmadığını kontrol edin. Bu hizmet kapalı olduğunda veya otomatik başlamadığında ORDS veritabanına erişemez.

### 3. Listener'ı CMD Üzerinden Başlatma

Yönetici olarak açılan CMD penceresinde listener durumunu kontrol edip servisi ayağa kaldırın:

```bat
lsnrctl status
lsnrctl start
```

### 4. PDB (Pluggable Database) Açma ve Kalıcı Hale Getirme

`lsnrctl status` çıktısında ilgili veritabanı servisi (ör. `test`) görünmüyorsa SQL*Plus ile bağlanıp veritabanını açın ve sonraki yeniden başlatmalarda kapanmaması için durumunu kaydedin:

```bat
sqlplus / as sysdba
```

```sql
ALTER PLUGGABLE DATABASE ALL OPEN;
ALTER PLUGGABLE DATABASE ALL SAVE STATE;
ALTER SYSTEM REGISTER;
EXIT;
```

### 5. Apache Tomcat Servisini Yeniden Başlatma

Listener ve veritabanı ayağa kalktıktan sonra bağlantı hâlâ kurulmuyorsa **Apache Tomcat** servisini yeniden başlatın. Tomcat başlangıç aşamasında veritabanı havuzunu başlattığı için listener aktif olduktan sonra yeniden başlatılması gerekir.
4. Oracle SQL Developer (Windows 11) Grafik Arayüz Yırtılma Sorunu — README.mdMarkdown# Oracle SQL Developer (Windows 11) Grafik Arayüz Yırtılma Sorunu ve Çözümü

## Sorun

Oracle SQL Developer'ın güncel sürümünde Windows 11 üzerinde ilk açılışta grafik arayüzde ciddi yırtılmalar, üst üste binmeler ve okunamayan pencere/buton bozulmaları meydana gelir.

![Bozuk Arayüz ve Preferences Menüsü](images/01-preferences-menu.webp)

## Çözüm (Look and Feel Değişikliği)

Arayüz bozuk olsa bile tema ayarını `Oracle` yerine `Windows` olarak değiştirdiğinizde sorun tamamen çözülür:

1. Üst menüden **`Tools`** > **`Preferences...`** seçeneğine tıklayın.
2. Açılan **Preferences** penceresinde **`Look and Feel`** açılır listesinden varsayılan olarak seçili gelen **`Oracle`** yerine **`Windows`** seçeneğini seçin.
   ![Look and Feel Windows Seçimi](images/02-look-and-feel-windows.webp)
3. Pencerenin sağ alt köşesindeki butonlar görsel bozulma nedeniyle görünmeyebilir. Sağ alt köşede solda **OK (Tamam)**, onun hemen sağında **Cancel (İptal)** butonu bulunur; konumunu tahmin ederek **OK** butonuna tıklayın.
4. Ardından açılan **`Confirm Restart`** onay penceresi de boş/bozuk görünecektir. Yine sağ alt kısımdaki onay (**Yes / OK**) butonunun konumunu tahmin ederek tıklayın.
   ![Confirm Restart Penceresi](images/03-confirm-restart.webp)
5. SQL Developer yeniden başladığında **Windows** görünümüyle açılır ve tüm grafik bozulmaları ortadan kalkar.
(Not: 4. README'deki görsel yollarını kendi repo klasör yapına göre düzenleyip yüklediğin 3 ekran görüntüsünü images/ klasörüne ekleyebilirsin: Tools > Preferences menüsü, Look and Feel: Windows seçimi ve boş Confirm Restart penceresi.)   5. Apache Tomcat Üzerinde ORDS HTTP 500 Hatası — README.mdMarkdown# Apache Tomcat Üzerinde ORDS HTTP 500 Hatası ve Çözümü

## Sorun

ORDS, Apache Tomcat üzerinde deploy edildiğinde Türkçe Windows dil ayarları nedeniyle veya yapılandırma dizini tanımlı olmadığında **HTTP 500** hatası verir.

## Çözüm

1. Apache Tomcat yapılandırma aracını (**Configure Tomcat** / `tomcatXw.exe`) açın.
2. Üst sekmelerden **`Java`** sekmesine geçin.
3. **`Java Options`** metin alanının en altına aşağıdaki satırları ekleyin:

```text
-Duser.language=en
-Duser.country=US
-Dconfig.url=C:\oracle\ords_25.1
```

4. Değişiklikleri **Apply / OK** diyerek kaydedin ve Apache Tomcat servisini yeniden başlatın.