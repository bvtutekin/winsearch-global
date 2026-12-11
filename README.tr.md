# WinSearch Global

**Windows'un yerleşik arama kapsamını bağlı sürücülere genişletin.**

[![Platform](https://img.shields.io/badge/platform-Windows-0078D4)](https://github.com/bvtutekin/winsearch-global) ![Arayüz](https://img.shields.io/badge/arayüz-İngilizce-informational) ![Durum](https://img.shields.io/badge/durum-deneysel-orange) [![Lisans: MIT](https://img.shields.io/badge/Lisans-MIT-green.svg)](LICENSE)

[English](README.md) · Türkçe

## Genel bakış

WinSearch Global, Windows'un yerleşik arama dizininin bağlı SSD, HDD ve desteklenen çıkarılabilir sürücüleri kapsayacak şekilde yapılandırılmasını otomatikleştiren, hafif ve taşınabilir bir yardımcı araçtır.

Ayrı bir arama motoru kurmak yerine Windows Search, PowerShell ve Windows Search COM API altyapısını kullanarak indeksleme kapsamını genişletir, gelişmiş aramayı yapılandırır ve indeksleme durumunu görüntüler. PowerShell ve C# kodlarını içeren, kaynak kodu okunabilir tek bir BAT dosyası olarak dağıtılır.

## Özellikler

- Kullanıma hazır sabit ve çıkarılabilir sürücüleri otomatik algılar.
- Gelişmiş aramayı yapılandırır ve uygun sürücülerin kök dizinlerini Windows arama dizinine ekler.
- Tüm algılanan sürücüleri veya yalnızca sabit sürücüleri ekleme seçenekleri sunar.
- Sürücü harflerini, etiketlerini, dosya sistemlerini ve bildirilen indeksleme kapsamını görüntüler.
- Erişilebildiğinde indekslenen ve sırada bekleyen öğe sayılarını gösterir.
- Gerektiğinde Windows Search hizmetini başlatır veya yeniden başlatır.
- Varsayılana sıfırlama ve komut satırı seçenekleri sunar.
- Üçüncü taraf yazılım kurulumu gerektirmez; arayüz dili İngilizcedir.

## İşletim sistemi uyumluluğu

| İşletim sistemi | Durum |
| --- | --- |
| Windows 11 | Ana hedef platform; tüm sürüm ve yapı numaraları bağımsız olarak doğrulanmadı |
| Windows 10 (1903–22H2) | Uyumlu olması bekleniyor; çalışma testi bekleniyor |
| Daha eski Windows sürümleri | Projenin destek kapsamı dışında |
| Windows Server | Test edilmedi; hedef platform değil |
| macOS / Linux | Uyumsuz |

Gereksinimler: Windows PowerShell 5.1, Windows Search hizmeti (`WSearch`), çalışan Windows Search COM bileşenleri ve yapılandırma değişiklikleri için yönetici yetkisi. Kurumsal cihaz politikaları değişiklikleri engelleyebilir. Tüm işlemci mimarileri ve dosya sistemleri bağımsız olarak test edilmedi.

## İndirme ve çalıştırma

1. [WinSearchGlobal.bat](https://github.com/bvtutekin/winsearch-global/blob/main/WinSearchGlobal.bat) dosyasını açıp ham dosya indirme seçeneğini kullanın veya **Code → Download ZIP** ile depoyu indirin.
2. Çalıştırmadan önce kaynak kodunu inceleyin.
3. `WinSearchGlobal.bat` dosyasına çift tıklayın ve istenirse yönetici iznini onaylayın.
4. Menüden istediğiniz işlemi seçin. İndeksleme arka planda devam eder.

## Menü seçenekleri

| Seçenek | İşlev |
| --- | --- |
| `1` | Algılanan sabit ve çıkarılabilir sürücüleri dahil et |
| `2` | Yalnızca sabit sürücüleri dahil et; yeni çıkarılabilir sürücü kapsamı ekleme |
| `3` | İndeksleme durumunu yenile |
| `4` | Varsayılan arama kapsamını ve Klasik modu geri getir |
| `0` | Yapılandırma değişikliği uygulamadan çık |

**Önemli:** menüde Enter tuşuna basmak `1` numaralı işlemi seçer. Çıkmak için `0` seçin. `2` numaralı seçenek daha önce eklenen çıkarılabilir sürücü kapsamlarını kaldırmaz. Windows tarafından sabit disk olarak bildirilen harici sürücüler de dahil edilebilir.

## Komut satırı kullanımı

Komut İstemi'nde BAT dosyasının bulunduğu klasörde çalıştırın:

```bat
WinSearchGlobal.bat
WinSearchGlobal.bat /status
WinSearchGlobal.bat /auto
```

- Parametresiz: Etkileşimli menüyü açar.
- `/status`: Yönetici izni istemeden ve arama ayarlarını değiştirmeyi amaçlamadan mevcut hizmet, indeksleme ve sürücü durumunu sorgular.
- `/auto`: Algılanan uygun sürücülerin tümü için yapılandırmayı doğrudan başlatır; gerekirse yönetici izni ister. Yalnızca sistem ayarlarını değiştirmek istediğinizde kullanın.

## Nasıl çalışır?

BAT başlatıcısı Windows PowerShell'i çağırır. PowerShell, gömülü C# birlikte çalışabilirlik tanımlarını derleyerek Windows Search COM API üzerinden `SystemIndex` kataloğuna erişir. Araç `HKLM\SOFTWARE\Microsoft\Windows Search` altındaki `EnableFindMyFiles` ve `DisableAutomaticRemovableDriveIndexing` kayıt defteri değerlerini değiştirir, algılanan sürücülerin kapsam kurallarını ekler ve yapılandırmayı uygulamak için `WSearch` hizmetini yeniden başlatır. Mümkün olduğunda eklenen kök dizinlerin yeniden indekslenmesini ister.

Bu proje alternatif bir arama motoru değildir; dosya izinlerini, indeksleme istisnalarını veya Windows politikalarını aşmaz. Ağ sürücüleri ve optik ortamlar hedeflenmez. Desteklenen içerikler, arama sonuçları ve çıkarılabilir sürücü davranışları Windows'a ve dosya sistemine bağlıdır. Kök dizinin dahil görünmesi tüm dosyaların indekslendiğini kanıtlamaz.

## Güvenlik ve sınırlamalar

> [!WARNING]
> Bu araç sistem genelindeki Windows Search ayarlarını değiştirir. Çalıştırmadan önce mevcut indeksleme yapılandırmanızı inceleyin. Kurumsal bilgisayarlarda sistem yöneticinize danışın.

- İlk indeksleme dakikalar veya saatler sürebilir; işlemci, disk, pil ve indeks depolama alanı kullanımını artırabilir.
- Genişletilmiş indeksleme, Windows izinlerine bağlı olarak daha fazla yerel dosyanın arama sonuçlarında görünmesini sağlayabilir.
- Sıfırlama işlemi varsayılan tarama kapsamlarını ve Klasik modu geri getirir; önceki özel ayarlarınızın **yedeklenmesi veya geri yüklenmesi değildir**. Değişiklik yapmadan önce mevcut özel kapsamları ve hizmet ayarlarını kaydedin.
- Bazı COM hataları şu anda kullanıcıya bildirilmeden yakalanır. Durum veya başarı mesajları her işlemin sonucunu doğru yansıtmayabilir. Sonucu Windows İndeksleme Seçenekleri üzerinden doğrulayın.
- Script, kasıtlı ağ isteği veya telemetri içermez. PowerShell'in işlem düzeyinde `ExecutionPolicy Bypass` seçeneğini kullanır ve değişiklikler için yönetici erişimi ister.
- Proje deneysel aşamadadır. İndeksleme yapılandırmanız önemliyse önce bir test bilgisayarında veya sanal makinede deneyin.

## Sorun giderme

Arama sonuçları eksikse `WSearch` hizmetinin çalıştığını, ilgili konumun İndeksleme Seçenekleri'nde bulunduğunu ve indekslemenin tamamlanması için yeterli zaman geçtiğini kontrol edin. Çıkarılabilir sürücüleri yeniden bağlayıp aracı tekrar çalıştırın. Kurumsal politikalar tarafından engellenen işlemler için bu kısıtlamaları aşmaya çalışmayın.

Ek bilgi: [Microsoft Windows arama indeksleme belgeleri](https://support.microsoft.com/tr-tr/windows/experience/performance-optimization/search-indexing-in-windows) ve [Windows Search kapsam API belgeleri](https://learn.microsoft.com/en-us/windows/win32/api/searchapi/nn-searchapi-isearchcrawlscopemanager).

## Katkıda bulunma

Hata bildirimleri, uyumluluk raporları ve pull request'ler kabul edilir. Sorun bildirirken Windows sürümünüzü ve yapı numarasını (`winver`), sürücü türünü, dosya sistemini, seçilen işlemi ve varsa hata mesajlarını paylaşın. Kişisel dosya yollarınızı ve hassas bilgileri gizleyin.

[Sorun bildir](https://github.com/bvtutekin/winsearch-global/issues)

## Lisans

[MIT Lisansı](LICENSE) kapsamında, herhangi bir garanti verilmeksizin dağıtılır. Microsoft ile bağlantısı olmayan bağımsız bir projedir.

## Geliştirici

**bvtutekin** tarafından geliştirildi · [Web sitesi](https://bvtutekin.com) · [GitHub](https://github.com/bvtutekin)
