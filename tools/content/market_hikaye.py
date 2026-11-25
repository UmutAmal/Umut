#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""bibo-market HİKÂYE ÜRETECİ — 8 bölge × 20 bölüm = 160.

═══════════════════════════════════════════════════════════════════════════
ANLATI İSKELETİ
═══════════════════════════════════════════════════════════════════════════

Mevcut 20 bölüm (bölge 0) şunu kuruyor: Bibo, ninesinin köşedeki dükkânını
devralır. Komşular: KOKO (fırıncı), NİNE (yaşlı komşu), PIXEL (postacı),
MUHTAR. Gizem: **ninenin tarif defteri** — nerede olduğunu kimse bilmiyor.

Yedi yeni bölge o gizemi çözer. Her bölge bir kişi, bir mekân ve defterin
bir parçasını getirir:

  1 MANAV   · DEDE TOHUM  — ilk sayfa bir tohum paketinin içinde
  2 FIRIN   · MAYIS       — fırının tuğlasından çıkan sayfalar ŞİFRELİ
  3 IZGARA  · ŞEF ATEŞ    — karşıya rakip açılır; sayfalar yanık
  4 DENİZ   · KAPTAN DENİZ— nine meğer denize açılmış; uzak tarifler
  5 İÇECEK  · BARİSTA SU  — şifre kahve başında çözülür
  6 MUTFAK  · USTA DEMİR  — ninenin kendi mutfağı; gerçek ortaya çıkar
  7 ŞENLİK  · herkes      — defter tamamlanır ve KASABAYA verilir

Çözüm şu: nine defteri saklamamış, **parça parça komşulara dağıtmış**.
Çünkü bir tarif ancak paylaşılırsa yaşar. Bibo'nun öğrendiği şey bu.

═══════════════════════════════════════════════════════════════════════════
NEDEN AYRI DOSYA
═══════════════════════════════════════════════════════════════════════════

160 bölüm koda sığmaz ve koda gömülü metin çevrilemez. Bölge 0'ın mevcut 20
bölümü OLDUĞU GİBİ korunur — sesi tutturan asıl metin odur, yeniden yazmak
kaliteyi düşürürdü.
"""
import json, os, sys

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..",
                                   "games", "bibo-market"))
YOL = os.path.join(KOK, "data", "content", "hikaye.json")

def b(t, *l):
    return {"t": t, "l": list(l)}

BOLGELER = {}

# ═══════════════════════════════════════════════════════════════════════════
# BÖLGE 1 · MANAV — "Toprağa sor" notunun karşılığı
# ═══════════════════════════════════════════════════════════════════════════
BOLGELER[1] = [
 b("TEZGÂH DIŞARI TAŞIYOR",
   "BİBO: Dükkâna sığmıyoruz artık. Kaldırıma bir tezgâh kursam?",
   "MUHTAR: Kur bakalım. Ama sabah altıda açacaksın, manavlık şaka değil."),
 b("DEDE TOHUM",
   "DEDE TOHUM: Sen Zeynep'in torunu musun?",
   "BİBO: Nine'mi tanıyor muydunuz?",
   "DEDE TOHUM: Tanımak mı? Bu kasabada ne ekildiyse önce ona sorulurdu."),
 b("İLK KASA",
   "DEDE TOHUM: Al bakalım. İlk kasan benden olsun.",
   "BİBO: Karşılığında ne vereyim?",
   "DEDE TOHUM: Sat da gör. Karşılığı kendiliğinden gelir."),
 b("SABAH ALTI",
   "BİBO: Hayatımda bu kadar erken kalkmamıştım.",
   "KOKO: Fırıncılar dörtte kalkar. Şımarma."),
 b("ÇÜRÜK ELMA",
   "BİBO: Kasanın dibindekiler çürümüş.",
   "DEDE TOHUM: Alttakini üste koyacaksın. Her sabah. Bu işin tek sırrı bu."),
 b("TERAZİ",
   "PIXEL: Bu terazi çok eski. Ninenden mi kaldı?",
   "BİBO: Altında bir kazıma var: 'Z + D, 1971'.",
   "DEDE TOHUM: ...Onu görmeyeli elli yıl oldu."),
 b("TOHUM PAKETİ",
   "DEDE TOHUM: Nine'n bana bir paket bırakmıştı. Açmadım, çünkü sana aitti.",
   "BİBO: İçinden tohum değil, KATLANMIŞ BİR SAYFA çıktı."),
 b("İLK SAYFA",
   "BİBO: 'Domates çorbası. Ateşi kısacaksın. Acele eden çorba tuzlanır.'",
   "KOKO: Bu onun el yazısı!",
   "BİBO: Demek defter gerçekten var."),
 b("SAYFA NUMARASI",
   "BİBO: Köşesinde bir sayı var: 'sf. 14'.",
   "PIXEL: On dördüncü sayfa. Peki diğer on üçü nerede?",
   "BİBO: İşte asıl soru bu."),
 b("SERA",
   "DEDE TOHUM: Arkada boş bir sera var. İstersen senin olsun.",
   "BİBO: Neden bana bu kadar iyi davranıyorsunuz?",
   "DEDE TOHUM: İyilik değil bu. Borç ödüyorum."),
 b("İLK HASAT",
   "BİBO: Seradan ilk domatesler çıktı!",
   "KOKO: Tadına baktım... Bibo, bu tam onun domatesi."),
 b("KOMŞU KAVGASI",
   "NİNE: Manav açtın diye pazarcı Halil küsmüş.",
   "BİBO: Ben kimsenin ekmeğiyle oynamak istemem.",
   "NİNE: O zaman git konuş. Küslük tezgâhta çözülmez, sofrada çözülür."),
 b("HALİL'İN TEZGÂHI",
   "BİBO: Halil abi, benim mevsimlik almam, sizin kışlığınız. Bölüşelim mi?",
   "HALİL: ...Sen gerçekten Zeynep'in torunusun."),
 b("PAZARTESİ SESSİZLİĞİ",
   "BİBO: Pazartesileri kimse gelmiyor.",
   "DEDE TOHUM: Gelmez. Pazartesi sen dinlenirsin, tezgâh değil."),
 b("YAĞMUR",
   "PIXEL: Tezgâhın üstü açık, her şey ıslandı!",
   "BİBO: Muşamba lazım.",
   "KOKO: Fırının arkasında bir tane var. Nine'nden kalma."),
 b("MUŞAMBANIN ALTINDA",
   "BİBO: Muşambaya bir şey dikilmiş... bir cep!",
   "BİBO: İçinde bir sayfa daha. 'sf. 3'."),
 b("İKİ SAYFA",
   "BİBO: Üçüncü ve on dördüncü sayfa. Aralarında on sayfa var.",
   "PIXEL: Yani defter parçalanmış. Ya da... dağıtılmış."),
 b("DEDE TOHUM'UN İTİRAFI",
   "DEDE TOHUM: Zeynep bana bir şey söyletmişti. Sırası gelince söyleyecektim.",
   "BİBO: Sırası geldi mi?",
   "DEDE TOHUM: Henüz değil. Ama yaklaşıyorsun."),
 b("MANAV DOLDU",
   "MUHTAR: Kaldırım tezgâhı kasabanın en kalabalık yeri oldu.",
   "BİBO: Nine'm görseydi ne derdi acaba?",
   "NİNE: 'Alttakini üste koy' derdi. Başka bir şey demezdi."),
 b("SONRAKİ KAPI",
   "KOKO: Bibo, fırında konuşmamız gereken bir şey var.",
   "BİBO: Ne oldu?",
   "KOKO: Tuğlanın arkasındaki çekmece... bir tane değilmiş."),
]

# ═══════════════════════════════════════════════════════════════════════════
# BÖLGE 2 · FIRIN — şifreli sayfalar
# ═══════════════════════════════════════════════════════════════════════════
BOLGELER[2] = [
 b("İKİNCİ ÇEKMECE",
   "KOKO: Tuğlaları saydım. Fırının arkasında ikinci bir boşluk var.",
   "BİBO: Açalım mı?",
   "KOKO: Açarsak fırın soğur. Bir günlük ekmek gider.",
   "BİBO: Aç."),
 b("MAYIS",
   "MAYIS: Merhaba! Çıraklık için gelmiştim, ama duvar yıkıyorsunuz galiba.",
   "KOKO: Tam zamanında geldin evlat. Tut şu keskiyi."),
 b("ALTI SAYFA",
   "BİBO: Altı sayfa! Ama... bunlar okunmuyor.",
   "MAYIS: Harfler var ama kelime yok. Şifreli bu."),
 b("MAYIS'IN GÖZÜ",
   "MAYIS: Her sayfanın altında bir sayı var. 2, 5, 5, 3, 8...",
   "KOKO: Bu çocuk on beş dakikada benim on beş yılda göremediğimi gördü."),
 b("FIRIN SOĞUDU",
   "KOKO: Bir günlük ekmeğimiz gitti.",
   "BİBO: Zararını karşılarım.",
   "KOKO: Karşılamazsın. Ortak olursun."),
 b("ORTAKLIK",
   "KOKO: Fırın benim, un senin, emek Mayıs'ın. Üçe bölüşürüz.",
   "MAYIS: Ben daha ilk günümdeyim!",
   "KOKO: Öyleyse ilk günü iyi geçir."),
 b("MAYA",
   "KOKO: Bu maya kırk yaşında. Nine'n vermişti.",
   "BİBO: Kırk yıl nasıl yaşar bir maya?",
   "KOKO: Her gün beslersen yaşar. İnsan gibi."),
 b("İLK EKMEĞİM",
   "MAYIS: Bibo abi, ilk ekmeğim çıktı!",
   "BİBO: Biraz yanmış.",
   "MAYIS: Yanmış tarafını ben yerim."),
 b("SAYILAR",
   "BİBO: 2, 5, 5, 3, 8, 1. Bir anahtar bu.",
   "PIXEL: Belki sayfa numaraları?",
   "MAYIS: Ya da harf sırası. Ama hangi kelimenin?"),
 b("KOKO'NUN HATIRASI",
   "KOKO: Zeynep bir keresinde demişti ki: 'Bir tarifi saklamak, onu öldürmektir.'",
   "BİBO: O zaman neden şifrelemiş?"),
 b("GECE VARDİYASI",
   "MAYIS: Bütün gece uğraştım. Çözemedim.",
   "BİBO: Uyu biraz.",
   "MAYIS: Uyuyamam. İlk defa bir işin parçasıyım."),
 b("UN KAVGASI",
   "KOKO: Değirmenci fiyatı iki katına çıkardı.",
   "BİBO: Dede Tohum'un buğdayı var.",
   "KOKO: O buğday ekmeklik değil ki.",
   "BİBO: Deneyelim."),
 b("KÖY BUĞDAYI",
   "MAYIS: Hamur tutmuyor... ama kokusu bambaşka.",
   "KOKO: Kırk yıldır bu kokuyu aramıştım."),
 b("MÜŞTERİ KUYRUĞU",
   "MUHTAR: Fırının önünde kuyruk var. Kasabada böyle şey görülmedi.",
   "KOKO: Ekmek aynı ekmek. Değişen buğday."),
 b("YEDİNCİ SAYFA",
   "BİBO: Un çuvalının dibinden bir sayfa daha çıktı. 'sf. 7'.",
   "MAYIS: Bu şifresiz! Okunuyor!"),
 b("YEDİNCİ SAYFA — METİN",
   "BİBO: 'Yanık tarafını sen ye. Müşteriye güzelini ver.'",
   "MAYIS: ...Bunu ben dün söylemiştim."),
 b("TESADÜF DEĞİL",
   "KOKO: Bibo, bu defter tarif defteri değil.",
   "BİBO: Ya ne?",
   "KOKO: Bilmiyorum. Ama tariflerden fazlası var içinde."),
 b("MAYIS'IN SORUSU",
   "MAYIS: Nine'niz beni tanımıyordu ki. Nasıl benim sözümü yazmış?",
   "BİBO: Yazmamış. Aynı şeyi öğrenen herkes aynı sözü söylüyor."),
 b("FIRIN ISINDI",
   "KOKO: Fırın yeniden yandı. Bu sefer daha iyi çekiyor.",
   "BİBO: Duvarı açtığımız için mi?",
   "KOKO: Hava akımı. Bazen bir şeyi açmak gerekiyor."),
 b("KARŞIDAKİ DÜKKÂN",
   "PIXEL: Karşıya birisi taşınıyor. Kocaman bir ızgara indirdiler.",
   "KOKO: Eyvah.",
   "BİBO: Ne oldu?",
   "KOKO: Şef Ateş geldi."),
]

# ═══════════════════════════════════════════════════════════════════════════
# BÖLGE 3 · IZGARA — rakip karşıya açılır, sayfalar yanık
# ═══════════════════════════════════════════════════════════════════════════
BOLGELER[3] = [
 b("ŞEF ATEŞ",
   "ŞEF ATEŞ: On yıl büyük şehirde çalıştım. Burada üç ayda kral olurum.",
   "BİBO: Hoş geldiniz demeye gelmiştim.",
   "ŞEF ATEŞ: Ben rakibime hoş geldin demem."),
 b("KUYRUK KARŞIYA GEÇTİ",
   "MAYIS: Bibo abi, bizim kuyruk karşıya geçti.",
   "KOKO: Et kokusu ekmek kokusunu bastırır. Bu kadar basit."),
 b("BİZ DE IZGARA KURALIM",
   "BİBO: Arkaya bir ızgara kurabilir miyiz?",
   "KOKO: Kurabiliriz. Ama onun gibi yaparsak onun kopyası oluruz."),
 b("KÖMÜR",
   "DEDE TOHUM: Meşe kömürü ver diyorlar. Ben asma çubuğu yakarım.",
   "BİBO: Fark eder mi?",
   "DEDE TOHUM: Bir dene de gör."),
 b("İLK KÖFTE",
   "MAYIS: Kömürden başka bir koku geliyor!",
   "NİNE: Bu kokuyu biliyorum. Zeynep pazar sabahları böyle yakardı."),
 b("ŞEF ATEŞ'İN ZİYARETİ",
   "ŞEF ATEŞ: Ne yakıyorsunuz siz?",
   "BİBO: Asma çubuğu.",
   "ŞEF ATEŞ: ...Bunu büyük şehirde bin liraya satıyorlar."),
 b("TEKLİF",
   "ŞEF ATEŞ: Tarifini satın alayım.",
   "BİBO: Tarif değil ki bu. Sadece asma çubuğu.",
   "ŞEF ATEŞ: Her şeyin bir fiyatı vardır.",
   "BİBO: Olmayanı da vardır."),
 b("YANGIN",
   "PIXEL: KARŞIDA YANGIN VAR!",
   "KOKO: Su! Herkes su taşısın!"),
 b("SÖNDÜRME",
   "BİBO: Şef, iyi misiniz?",
   "ŞEF ATEŞ: Dükkânım... on yıllık birikimim...",
   "BİBO: Bu gece bizde kalırsınız."),
 b("SABAH",
   "ŞEF ATEŞ: Neden yardım ettiniz? Ben size hoş geldin bile demedim.",
   "KOKO: Bu kasabada komşu yanarken kimse ekmek yemez."),
 b("YANIK SAYFALAR",
   "ŞEF ATEŞ: Enkazda bunlar vardı. Benim değiller.",
   "BİBO: Bunlar... nine'min sayfaları! Kenarları yanmış.",
   "ŞEF ATEŞ: Dükkânı satın aldığımda tavan arasındaydılar."),
 b("DÖRT SAYFA DAHA",
   "MAYIS: sf. 9, 11, 12, 15. Yanık ama okunuyor.",
   "BİBO: Onlar da şifreli."),
 b("ŞEF ATEŞ KALIYOR",
   "ŞEF ATEŞ: Gidecek yerim yok. Izgaranızın başına geçebilir miyim?",
   "KOKO: Ortaklık dörde bölünür o zaman.",
   "ŞEF ATEŞ: Ben pay istemiyorum. Sadece ateş istiyorum."),
 b("İKİ USTA",
   "ŞEF ATEŞ: Sen etin suyunu kaçırıyorsun.",
   "KOKO: Sen hamurun havasını kaçırıyorsun.",
   "MAYIS: İkiniz de haklısınız ve ikiniz de sinir bozucusunuz."),
 b("MARİNE",
   "ŞEF ATEŞ: Nine'nizin marinesini denedim. Sirke yok, nar ekşisi yok.",
   "BİBO: Ne var peki?",
   "ŞEF ATEŞ: Sabır. Sadece sabır."),
 b("BÜYÜK ŞEHİRDEN MEKTUP",
   "PIXEL: Şef'e bir mektup var. Eski restoranından.",
   "ŞEF ATEŞ: Geri çağırıyorlar. Baş şef olarak."),
 b("KARAR",
   "BİBO: Gitmelisiniz. Böyle bir teklif ikinci kez gelmez.",
   "ŞEF ATEŞ: Gelmez. Ama burada bir şey öğreniyorum ve o da ikinci kez gelmez."),
 b("MEKTUBA CEVAP",
   "ŞEF ATEŞ: Yazdım: 'Teşekkür ederim, ben kendi ateşimi buldum.'",
   "MAYIS: Bu bir tarif gibi konuştunuz.",
   "ŞEF ATEŞ: Sus da kömürü çevir."),
 b("ONBİR SAYFA",
   "BİBO: Elimizde on bir sayfa var. Yedisi şifreli.",
   "MAYIS: Anahtar hâlâ yok."),
 b("LİMANA GEMİ GELDİ",
   "PIXEL: Limana bir gemi yanaştı. Kaptan seni soruyormuş.",
   "BİBO: Beni mi? Ben hayatımda denize gitmedim.",
   "PIXEL: Kaptan öyle demiyor."),
]

# ═══════════════════════════════════════════════════════════════════════════
# BÖLGE 4 · DENİZ & ASYA — nine meğer denize açılmış
# ═══════════════════════════════════════════════════════════════════════════
BOLGELER[4] = [
 b("KAPTAN DENİZ",
   "KAPTAN DENİZ: Zeynep'in torunu sen misin?",
   "BİBO: Nine'mi herkes tanıyor galiba.",
   "KAPTAN DENİZ: Herkes değil. Ben onunla üç kez denize açıldım."),
 b("İNANMIYORUM",
   "BİBO: Nine'm kasabadan hiç çıkmadı ki.",
   "KAPTAN DENİZ: Sana öyle demiş. Bana da 'torunuma söyleme' demişti."),
 b("GEMİDEKİ SANDIK",
   "KAPTAN DENİZ: Bu sandığı otuz yıldır taşıyorum. Onundu.",
   "BİBO: Neden şimdi getirdiniz?",
   "KAPTAN DENİZ: 'Dükkânı açtığında getir' demişti."),
 b("SANDIĞIN İÇİ",
   "BİBO: Baharatlar... hiç görmediğim baharatlar.",
   "MAYIS: Ve bir defter kapağı! Ama içi boş."),
 b("BOŞ KAPAK",
   "BİBO: Demek defterin kapağı buradaymış.",
   "KOKO: Kapak var, sayfalar dağınık. Bu tesadüf olamaz."),
 b("UZAK TARİFLER",
   "KAPTAN DENİZ: Bu balığı doğuda böyle keserler.",
   "ŞEF ATEŞ: Ben on yıl büyük şehirde bunu öğrenemedim."),
 b("PİRİNÇ",
   "KAPTAN DENİZ: Pirinci yıkamayacaksın. Nişastası tutkaldır.",
   "MAYIS: Ama annem hep yıkardı.",
   "KAPTAN DENİZ: Annen pilav yapıyordu. Biz top yapıyoruz."),
 b("İLK SUŞİ",
   "MUHTAR: Bu ne şimdi? Çiğ balık mı?",
   "BİBO: Bir tadın.",
   "MUHTAR: ...Bunu kasabaya nasıl anlatacağız?"),
 b("KASABANIN TEPKİSİ",
   "NİNE: Millet 'Bibo çiğ balık satıyor' diye konuşuyor.",
   "BİBO: Ne yapayım?",
   "NİNE: Bedava dağıt. Korku ancak tadılınca geçer."),
 b("BEDAVA GÜN",
   "KOKO: Bütün kasaba geldi.",
   "ŞEF ATEŞ: Bedava olduğu için geldiler.",
   "KOKO: Ama ikinci kez parayla gelecekler."),
 b("BUHAR",
   "KAPTAN DENİZ: Buharda pişen yemek yalan söylemez.",
   "BİBO: Nasıl yani?",
   "KAPTAN DENİZ: Yağ hatayı saklar. Buhar saklamaz."),
 b("DENİZ'İN ANISI",
   "KAPTAN DENİZ: Zeynep bir limanda bir aşçıdan tarif istemişti.",
   "BİBO: Vermiş mi?",
   "KAPTAN DENİZ: Vermemiş. Zeynep de üç gün onun mutfağında bulaşık yıkamış."),
 b("ÜÇ GÜN",
   "BİBO: Üç gün bulaşık mı?",
   "KAPTAN DENİZ: Dördüncü gün adam tarifi kendisi anlatmış. 'Sen artık misafir değilsin' demiş."),
 b("İKİ SAYFA DAHA",
   "MAYIS: Sandığın astarında iki sayfa var! sf. 1 ve sf. 2.",
   "BİBO: Başlangıç sayfaları. Bunlar şifresiz."),
 b("BİRİNCİ SAYFA",
   "BİBO: 'Bu defter benim değil. Okuyanın.'",
   "KOKO: ...Zeynep."),
 b("İKİNCİ SAYFA",
   "BİBO: 'Şifreyi çözemezsen kimseye sorma. Birlikte otur, kahve iç, konuş. Cevap konuşmanın içinde.'",
   "MAYIS: Bu bir ipucu mu, öğüt mü?",
   "BİBO: Galiba ikisi de."),
 b("KAHVE",
   "ŞEF ATEŞ: Kasabada doğru dürüst kahve yapan yok.",
   "KAPTAN DENİZ: Limanda bir kız var. Su. Ondan iyisi yok."),
 b("DAVET",
   "BİBO: Su'yu davet edelim.",
   "PIXEL: Mektubu ben götürürüm. Postacıyım sonuçta."),
 b("KAPTAN GİDİYOR",
   "KAPTAN DENİZ: Gemi kalkıyor. Ama her mevsim uğrarım.",
   "BİBO: Nine'm için teşekkür ederim.",
   "KAPTAN DENİZ: Ona sen teşekkür etme. Sen devam et."),
 b("ONÜÇ SAYFA",
   "BİBO: On üç sayfa oldu. Kapak da elimizde.",
   "MAYIS: Yedisi hâlâ şifreli.",
   "BİBO: Ve bir kahvecimiz geliyor."),
]


# ═══════════════════════════════════════════════════════════════════════════
# BÖLGE 5 · İÇECEK — şifre kahve başında çözülür
# ═══════════════════════════════════════════════════════════════════════════
BOLGELER[5] = [
 b("BARİSTA SU",
   "SU: Mektubunuzu aldım. Ama bir şartım var.",
   "BİBO: Nedir?",
   "SU: Kimse bana ne yapacağımı söylemeyecek."),
 b("ÜST KAT",
   "SU: Dükkânın üstü boş. Orayı istiyorum.",
   "MUHTAR: Orası depo.",
   "SU: Artık değil."),
 b("İLK KAHVE",
   "ŞEF ATEŞ: Ben kahveden anlarım.",
   "SU: Anlamıyorsunuz. Bir yudum alın, sonra konuşun.",
   "ŞEF ATEŞ: ...Özür dilerim."),
 b("SESSİZLİK KURALI",
   "SU: İlk yudumda konuşulmaz.",
   "MAYIS: Neden?",
   "SU: Çünkü ilk yudum senin, ikincisi sohbetin."),
 b("ÜST KAT DOLDU",
   "PIXEL: Yukarısı tıklım tıklım. İnsanlar saatlerce oturuyor.",
   "KOKO: Oturup ne yapıyorlar?",
   "PIXEL: Konuşuyorlar. Sadece konuşuyorlar."),
 b("İKİNCİ SAYFA'NIN ANLAMI",
   "BİBO: Nine 'birlikte otur, kahve iç, konuş' demişti.",
   "SU: Şifreyi masaya koyun."),
 b("MASADAKİ SAYFALAR",
   "SU: Yedi sayfa, yedi sayı: 2, 5, 5, 3, 8, 1, 4.",
   "MAYIS: Denemediğimiz kalmadı."),
 b("SU'NUN SORUSU",
   "SU: Nine'niz neyi severdi?",
   "BİBO: ...Ne alaka?",
   "SU: Şifreyi kuran insan, şifreyi sevdiği şeyden kurar."),
 b("KOKO HATIRLIYOR",
   "KOKO: Zeynep'in bir sözü vardı. Her sabah söylerdi.",
   "BİBO: Neydi?",
   "KOKO: 'Bir sofra kurmak için önce bir sandalye çekeceksin.'"),
 b("SAYMAK",
   "MAYIS: BİR-SOF-RA... İkinci harf 'İ'. Beşinci harf...",
   "SU: Sayıları harf sırası olarak okuyun."),
 b("ŞİFRE ÇÖZÜLDÜ",
   "MAYIS: ÇÖZÜLDÜ! Anahtar o cümle!",
   "BİBO: Nine'm şifresini her sabah yüksek sesle söylemiş.",
   "KOKO: Ve hiçbirimiz duymamışız."),
 b("YEDİ SAYFA AÇILIYOR",
   "BİBO: sf. 5: 'Tuzu en sona bırak. Tuz karar demektir.'",
   "SU: Bu bir tarif değil.",
   "BİBO: Farkındayım."),
 b("DEFTER NE?",
   "MAYIS: Hiçbir sayfada tam bir tarif yok. Hepsi tek cümle.",
   "ŞEF ATEŞ: Tarif kitabı değil bu. Bir kurallar kitabı."),
 b("SU'NUN KAHVESİ",
   "SU: Ben de yazıyorum. Her müşteriden bir cümle.",
   "BİBO: Kaç oldu?",
   "SU: İki yüz on dört."),
 b("EKSİK SAYFALAR",
   "BİBO: 4, 6, 8, 10, 13 hâlâ yok.",
   "PIXEL: Beş sayfa.",
   "KOKO: Ve bir kişi kaldı."),
 b("USTA DEMİR",
   "NİNE: Zeynep'in tencerelerini kim yaptı sanıyorsunuz?",
   "BİBO: Kim?",
   "NİNE: Demir. Ama otuz yıldır kimseyle konuşmuyor."),
 b("NEDEN KONUŞMUYOR",
   "MUHTAR: Zeynep öldüğünde dükkânını kapattı. Bir daha açmadı.",
   "SU: O zaman kahve götürün."),
 b("İKİ FİNCAN",
   "SU: Bir fincan götürürsen misafir olursun. İki götürürsen sohbet.",
   "BİBO: Anladım."),
 b("KAPI",
   "BİBO: Usta Demir? Kahve getirdim. İki tane.",
   "DEMİR: ...Zeynep de böyle gelirdi."),
 b("İÇERİ",
   "DEMİR: Gir. Ama ellerini yıka. Burası bir atölye, mutfak değil.",
   "BİBO: Nine'm de öyle derdi.",
   "DEMİR: Kimden öğrendi sanıyorsun?"),
]

# ═══════════════════════════════════════════════════════════════════════════
# BÖLGE 6 · MUTFAK — ninenin kendi mutfağı, gerçek ortaya çıkar
# ═══════════════════════════════════════════════════════════════════════════
BOLGELER[6] = [
 b("ATÖLYE",
   "BİBO: Burada yüzlerce tencere var.",
   "DEMİR: Hepsi onun içindi. Hiçbirini teslim edemedim."),
 b("OTUZ YIL",
   "BİBO: Neden?",
   "DEMİR: Çünkü teslim edersem bitmiş olurdu. Ben bitmesini istemedim."),
 b("İLK TENCERE",
   "DEMİR: Bunu al. Dibi kalın, kenarı ince. Yavaş pişirir.",
   "BİBO: Neden yavaş?",
   "DEMİR: Çünkü acele eden çorba tuzlanır."),
 b("AYNI CÜMLE",
   "BİBO: Bu cümle on dördüncü sayfada yazıyor.",
   "DEMİR: Ben söyledim, o yazdı. Ya da o söyledi ben öğrendim. Artık bilmiyorum."),
 b("NİNENİN MUTFAĞI",
   "DEMİR: Evinin mutfağı hâlâ duruyor. Anahtarı bende.",
   "BİBO: Nine'min evi mi?",
   "DEMİR: Senin evin. Sadece henüz girmedin."),
 b("KAPININ ÖNÜ",
   "BİBO: Elim titriyor.",
   "KOKO: Bizim de. Gir hadi."),
 b("İÇERİDE",
   "BİBO: Her şey yerli yerinde. Sanki dün çıkmış.",
   "MAYIS: Masada bir bardak var. Yarısı dolu."),
 b("RAF",
   "BİBO: Rafta beş defter daha var!",
   "SU: Beş mi? Ama biz beş sayfa arıyorduk."),
 b("BEŞ DEFTER",
   "MAYIS: Bunlar boş. Hepsi bomboş.",
   "DEMİR: Boş değil. Doldurulmamış."),
 b("KUTUDAKİ BEŞ",
   "BİBO: Beş eksik sayfa da burada, bir kutuda.",
   "KOKO: Yani hiç saklanmamış. Sadece evinde durmuş."),
 b("SAYFA 4",
   "BİBO: 'Kimse tek başına sofra kuramaz.'",
   "ŞEF ATEŞ: ...Bunu bana yazmış sanki."),
 b("SAYFA 6",
   "BİBO: 'Rakibin komşundur. Komşun ortağındır. Ortağın ailendir.'",
   "ŞEF ATEŞ: Bu kesinlikle bana yazılmış."),
 b("SAYFA 8",
   "BİBO: 'Bir çırak al. Öğretmek, öğrenmenin ikinci yarısıdır.'",
   "MAYIS: Koko usta, ağlıyor musunuz?",
   "KOKO: Un kaçtı gözüme."),
 b("SAYFA 10",
   "BİBO: 'Uzak bir yere git. Dönünce mutfağın büyümüş olur.'",
   "SU: Kaptan haklıymış demek."),
 b("ONBEŞİNCİ SAYFA",
   "BİBO: 'Son sayfayı sen yazacaksın.'",
   "MAYIS: Son sayfa on üç mü?",
   "BİBO: Hayır. On beş sayfa var. On dördü dolu."),
 b("DEMİR'İN İTİRAFI",
   "DEMİR: Defteri ben dağıttım.",
   "BİBO: Siz mi?",
   "DEMİR: O öyle istedi. 'Hepsini bir yere koyma. Aramazlarsa bulmazlar' dedi."),
 b("NEDEN",
   "BİBO: Neden böyle bir şey istesin?",
   "DEMİR: Çünkü defteri bulmanı değil, dağıttığı insanları bulmanı istedi."),
 b("HERKES",
   "BİBO: Dede Tohum, Koko, Şef Ateş, Kaptan Deniz, Su, siz...",
   "DEMİR: Ve Mayıs. Onu sen buldun. O senin sayfan."),
 b("DEFTER TAMAMLANDI",
   "MAYIS: Kapağı taktım. On dört sayfa yerinde.",
   "BİBO: Bir sayfa boş."),
 b("ŞENLİK HAZIRLIĞI",
   "MUHTAR: Kasaba kış şenliği yapıyor. Meydanı size veriyoruz.",
   "BİBO: Hepimize.",
   "MUHTAR: Öyle dedim zaten."),
]

# ═══════════════════════════════════════════════════════════════════════════
# BÖLGE 7 · KIŞ ŞENLİĞİ — defter kasabaya verilir
# ═══════════════════════════════════════════════════════════════════════════
BOLGELER[7] = [
 b("MEYDAN",
   "PIXEL: Meydana yüz sandalye koyduk.",
   "MUHTAR: Az. İki yüz koy."),
 b("KAR",
   "MAYIS: Kar başladı!",
   "KOKO: Hamur soğukta daha iyi dinlenir. Kar bizden yana."),
 b("HERKES BURADA",
   "KAPTAN DENİZ: Gemiyi kışlığa çektim. Bu şenliği kaçırmam.",
   "DEDE TOHUM: Ben zaten hiç gitmedim ki."),
 b("SOFRA",
   "BİBO: Tek bir uzun masa kuralım. Herkes aynı masada otursun.",
   "MUHTAR: Kasabada böyle şey yapılmadı hiç.",
   "BİBO: O zaman ilk biz yapalım."),
 b("KİM NE YAPACAK",
   "KOKO: Ekmek benden.", "ŞEF ATEŞ: Ateş benden.",
   "SU: Kahve benden.", "DEDE TOHUM: Toprak benden."),
 b("BİBO NE YAPACAK",
   "MAYIS: Peki siz ne yapacaksınız Bibo abi?",
   "BİBO: Ben sandalye çekeceğim."),
 b("İLK TABAK",
   "NİNE: Elli yıldır bu meydanda yemek yenmedi.",
   "BİBO: Neden?",
   "NİNE: Kimse ilk tabağı koymaya cesaret edemedi."),
 b("BOŞ SANDALYE",
   "BİBO: Masanın başına bir boş sandalye koydum.",
   "DEMİR: Biliyorum kimin için."),
 b("ŞENLİK BAŞLIYOR",
   "MUHTAR: Kasabalılar! Bu sofrayı kuran tek bir kişi değil.",
   "MUHTAR: Ve kimse aç kalkmayacak."),
 b("ÇOCUKLAR",
   "MAYIS: Çocuklar mutfağa girmek istiyor.",
   "KOKO: Alsınlar önlükleri.",
   "ŞEF ATEŞ: Ama ateşe yaklaşmasınlar. Ben bakarım."),
 b("İLK ÇIRAKLAR",
   "MAYIS: Bugün ben usta oldum galiba.",
   "KOKO: Bir yılda mı?",
   "MAYIS: Siz öğrettiniz.",
   "KOKO: Hayır. Sen öğrendin. Farkı büyük."),
 b("SU'NUN DEFTERİ",
   "SU: İki yüz on dört cümle oldu. Hepsi müşterilerden.",
   "BİBO: Bu da bir defter.",
   "SU: Bu SENİN defterin değil ama."),
 b("KAPTANIN HEDİYESİ",
   "KAPTAN DENİZ: Bu sandık artık boş. Sen doldur.",
   "BİBO: Neyle?",
   "KAPTAN DENİZ: Gideceğin yerlerle."),
 b("DEDE TOHUM'UN SÖZÜ",
   "DEDE TOHUM: Sırası geldi.",
   "BİBO: Neyin sırası?",
   "DEDE TOHUM: Zeynep bana bir cümle söyletmişti: 'Ona söyle, borcumu ödedim.'"),
 b("BORÇ",
   "BİBO: Ne borcu?",
   "DEDE TOHUM: Gençken dükkânım battı. Zeynep üç yıl bedava un verdi.",
   "DEDE TOHUM: Sana kasa taşıdım, borç ödedim sandım. Meğer o başlangıçmış."),
 b("BOŞ KALAN SAYFA",
   "MAYIS: Bibo abi, son sayfa hâlâ boş.",
   "BİBO: Biliyorum. Ne yazacağımı da biliyorum."),
 b("BİBO YAZIYOR",
   "BİBO: 'Bu defter benim değil. Okuyanın.'",
   "KOKO: Ama o birinci sayfada yazıyor.",
   "BİBO: Evet. Defter böyle bitmiyor, böyle başlıyor."),
 b("DEFTER MEYDANDA",
   "BİBO: Defteri dükkâna koymuyorum. Meydana koyuyorum.",
   "MUHTAR: Ya çalınırsa?",
   "BİBO: Çalınamaz. Kopyalanır."),
 b("KOPYALAR",
   "PIXEL: On yedi kişi defteri elle kopyaladı.",
   "SU: Yarın kırk olur.",
   "DEMİR: Zeynep tam bunu istiyordu."),
 b("SON",
   "BİBO: Nine, dükkânı açtım.",
   "BİBO: Ama asıl açtığım dükkân değilmiş.",
   "BİBO: Sofraymış."),
]


def uret():
    mevcut = json.load(open(YOL, encoding="utf-8"))
    # BÖLGE 0 OLDUĞU GİBİ KORUNUR — sesi tutturan asıl metin odur.
    cikti = [h for h in mevcut if int(h.get("bolge", 0)) == 0]
    korunan = len(cikti)
    hatalar = []
    for bi in sorted(BOLGELER.keys()):
        bolumler = BOLGELER[bi]
        if len(bolumler) != 20:
            hatalar.append("bölge %d: %d bölüm — 20 olmalı" % (bi, len(bolumler)))
        for si, bl in enumerate(bolumler):
            if not bl["t"].strip():
                hatalar.append("bölge %d bölüm %d başlıksız" % (bi, si))
            if not bl["l"]:
                hatalar.append("bölge %d bölüm %d satırsız" % (bi, si))
            for satir in bl["l"]:
                if ":" not in satir:
                    hatalar.append("bölge %d bölüm %d: '%s' konuşan yok"
                                   % (bi, si, satir[:30]))
            cikti.append({"bolge": bi, "sira": len(cikti), "t": bl["t"], "l": bl["l"]})
    basliklar = [h["t"] for h in cikti]
    for t in set(basliklar):
        if basliklar.count(t) > 1:
            hatalar.append("başlık yineleniyor: '%s'" % t)
    if hatalar:
        for h in hatalar:
            print("HATA: %s" % h)
        return 1
    for i, h in enumerate(cikti):
        h["sira"] = i
    json.dump(cikti, open(YOL, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    satir = sum(len(h["l"]) for h in cikti)
    print("[hikaye] %d bölüm · %d replik · korunan(bölge 0): %d · yeni: %d"
          % (len(cikti), satir, korunan, len(cikti) - korunan))
    for bi in sorted({int(h["bolge"]) for h in cikti}):
        print("         bölge %d: %d bölüm" % (bi, sum(1 for h in cikti if h["bolge"] == bi)))
    return 0

if __name__ == "__main__":
    sys.exit(uret())
