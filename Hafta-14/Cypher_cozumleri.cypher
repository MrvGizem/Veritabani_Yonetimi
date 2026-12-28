// Öğretim elemanı – NovaMak. Her sorguyu ayrı çalıştırın.
// Standart Cypher; GDS, APOC ve yeni veri tabanı gerektirmez.

// 0. Kontrol
MATCH (a:Lab14Istasyon)-[r:LAB14_AKIS]->(b:Lab14Istasyon)
RETURN a,r,b;

// 1. Gelen ve çıkan bağlantı sayıları (Degree Centrality)
// İki aşamada toplulaştırma: gelen ve çıkan eşleşmelerin çarpımını engeller.
MATCH (i:Lab14Istasyon)
OPTIONAL MATCH (i)-[:LAB14_AKIS]->(hedef:Lab14Istasyon)
WITH i, count(DISTINCT hedef) AS Cikis
OPTIONAL MATCH (kaynak:Lab14Istasyon)-[:LAB14_AKIS]->(i)
RETURN i.kod AS Kod, i.ad AS Istasyon,
       Cikis, count(DISTINCT kaynak) AS Giris
ORDER BY Cikis DESC, Giris DESC, Kod;

// 2a. En az ilişkili yollardan biri (eşitlik varsa herhangi biri dönebilir)
MATCH (a:Lab14Istasyon {kod:'A'}), (f:Lab14Istasyon {kod:'F'})
MATCH p=shortestPath((a)-[:LAB14_AKIS*1..7]->(f))
RETURN [n IN nodes(p) | n.kod] AS Guzergah,
       length(p) AS IliskiSayisi,
       reduce(t=0,r IN relationships(p) | t+r.sure) AS ToplamSure;

// 2b. En düşük süreli yol. Bu 8 düğümlü pozitif ağırlıklı ağda
// en iyi basit yol için 7 adım yeterli. Büyük ağlarda yol sayısı çok artabilir.
MATCH p=(a:Lab14Istasyon {kod:'A'})-[:LAB14_AKIS*1..7]->(f:Lab14Istasyon {kod:'F'})
WITH p, reduce(t=0,r IN relationships(p) | t+r.sure) AS ToplamSure
RETURN [n IN nodes(p) | n.kod] AS Guzergah,
       length(p) AS IliskiSayisi, ToplamSure
ORDER BY ToplamSure ASC, IliskiSayisi ASC
LIMIT 1;

// 3. Zayıf bağlantılı bileşenler (küçük ağ için WCC eşdeğeri)
// Ok yok: yön dikkate alınmıyor; 0 adım başlangıç düğümünü içerir.
// DISTINCT aynı hedefe birden fazla yol bulunduğunda tekrarı engeller.
MATCH (a:Lab14Istasyon)-[:LAB14_AKIS*0..7]-(b:Lab14Istasyon)
WITH DISTINCT a,b
ORDER BY b.kod
WITH a,collect(b.kod) AS Istasyonlar
RETURN DISTINCT Istasyonlar,size(Istasyonlar) AS IstasyonSayisi
ORDER BY IstasyonSayisi DESC, Istasyonlar;

// 4. Jaccard - giden komşu kümeleri
// Gruplandırarak her düğümün doğrudan hedef kümesini bir kez hazırla.
MATCH (a:Lab14Istasyon)-[:LAB14_AKIS]->(x:Lab14Istasyon)
WITH a, collect(DISTINCT x.kod) AS hedefler
WITH collect({kod:a.kod,hedefler:hedefler}) AS komsular
UNWIND komsular AS i
UNWIND komsular AS j
WITH i,j WHERE i.kod < j.kod
WITH i,j,[x IN i.hedefler WHERE x IN j.hedefler] AS ortak
WITH i,j,ortak,
     size(i.hedefler)+size(j.hedefler)-size(ortak) AS Birlesim
WHERE size(ortak)>0
RETURN i.kod AS Istasyon1,j.kod AS Istasyon2,
       ortak AS OrtakHedefler, Birlesim AS BirlesimSayisi,
       toFloat(size(ortak))/Birlesim AS Jaccard
ORDER BY Jaccard DESC, Istasyon1, Istasyon2;
