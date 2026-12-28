// 14. Hafta - NovaMak üretim ağı
// Neo4j Query ekranına bu dosyanın tamamını kopyalayıp tek seferde çalıştırın.
// GDS gerektirmez. Önceki haftalara ait düğümleri silmez.
// MERGE sayesinde bu örnek tekrar çalıştırıldığında aynı düğümler/ilişkiler çoğalmaz.

UNWIND [
    {kod:'A', ad:'Hammadde kabul'},
    {kod:'B', ad:'Kesim'},
    {kod:'C', ad:'Ön işleme'},
    {kod:'D', ad:'Montaj'},
    {kod:'E', ad:'Yüzey işleme'},
    {kod:'F', ad:'Kalite kontrol'},
    {kod:'G', ad:'Yedek parça hazırlama'},
    {kod:'H', ad:'Yedek parça kontrol'}
] AS istasyon
MERGE (i:Lab14Istasyon {kod: istasyon.kod})
SET i.ad = istasyon.ad
WITH count(i) AS olusturulanIstasyon
UNWIND [
    {kaynak:'A', hedef:'B', sure:8},
    {kaynak:'A', hedef:'C', sure:3},
    {kaynak:'A', hedef:'D', sure:15},
    {kaynak:'B', hedef:'D', sure:5},
    {kaynak:'B', hedef:'E', sure:8},
    {kaynak:'B', hedef:'F', sure:10},
    {kaynak:'C', hedef:'B', sure:2},
    {kaynak:'C', hedef:'D', sure:7},
    {kaynak:'C', hedef:'E', sure:4},
    {kaynak:'D', hedef:'F', sure:2},
    {kaynak:'E', hedef:'D', sure:1},
    {kaynak:'E', hedef:'F', sure:5},
    {kaynak:'G', hedef:'H', sure:4}
] AS akis
MATCH (a:Lab14Istasyon {kod: akis.kaynak}),
      (b:Lab14Istasyon {kod: akis.hedef})
MERGE (a)-[r:LAB14_AKIS]->(b)
SET r.sure = akis.sure
RETURN olusturulanIstasyon AS IstasyonSayisi,
       count(r) AS AkisSayisi;
