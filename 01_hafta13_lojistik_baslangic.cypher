// Veri Tabani Yonetimi - 13. Hafta
// Rota ve sevkiyat laboratuvari: kurgusal egitim verileri.
// Ayri, bos bir Neo4j veritabaninda calistirin.
// Asagidaki tum kodu tek sorgu olarak calistirin.
// MERGE sayesinde ayni kurulum tekrar calistirildiginda yeni kopyalar olusmaz.

// 1. Depolar
MERGE (d1:Depo {depo_id: 'D01'})
SET d1.sehir = 'Bursa'
MERGE (d2:Depo {depo_id: 'D02'})
SET d2.sehir = 'Balıkesir'
MERGE (d3:Depo {depo_id: 'D03'})
SET d3.sehir = 'Eskişehir'
MERGE (d4:Depo {depo_id: 'D04'})
SET d4.sehir = 'Bilecik'
MERGE (d5:Depo {depo_id: 'D05'})
SET d5.sehir = 'Manisa'
MERGE (d6:Depo {depo_id: 'D06'})
SET d6.sehir = 'İzmir'

// 2. Tek yonlu tasima rotalari
MERGE (d1)-[r1:ROTA]->(d2)
SET r1.mesafe_km = 150
MERGE (d1)-[r2:ROTA]->(d3)
SET r2.mesafe_km = 140
MERGE (d1)-[r3:ROTA]->(d4)
SET r3.mesafe_km = 95
MERGE (d1)-[r4:ROTA]->(d6)
SET r4.mesafe_km = 430
MERGE (d2)-[r5:ROTA]->(d6)
SET r5.mesafe_km = 180
MERGE (d3)-[r6:ROTA]->(d6)
SET r6.mesafe_km = 330
MERGE (d4)-[r7:ROTA]->(d5)
SET r7.mesafe_km = 180
MERGE (d5)-[r8:ROTA]->(d6)
SET r8.mesafe_km = 40
MERGE (d2)-[r9:ROTA]->(d5)
SET r9.mesafe_km = 135

// 3. Sevkiyatlar
MERGE (s1:Sevkiyat {sevkiyat_id: 'S01'})
SET s1.palet = 18, s1.durum = 'Bekliyor'
MERGE (s2:Sevkiyat {sevkiyat_id: 'S02'})
SET s2.palet = 8, s2.durum = 'Bekliyor'
MERGE (s3:Sevkiyat {sevkiyat_id: 'S03'})
SET s3.palet = 12, s3.durum = 'Bekliyor'
MERGE (s4:Sevkiyat {sevkiyat_id: 'S04'})
SET s4.palet = 15, s4.durum = 'Tamamlandı'
MERGE (s5:Sevkiyat {sevkiyat_id: 'S05'})
SET s5.palet = 10, s5.durum = 'Bekliyor'

// 4. Sevkiyatlarin cikis ve varis depolari
MERGE (s1)-[:CIKIS]->(d1)
MERGE (s1)-[:VARIS]->(d6)
MERGE (s2)-[:CIKIS]->(d1)
MERGE (s2)-[:VARIS]->(d5)
MERGE (s3)-[:CIKIS]->(d2)
MERGE (s3)-[:VARIS]->(d6)
MERGE (s4)-[:CIKIS]->(d3)
MERGE (s4)-[:VARIS]->(d6)
MERGE (s5)-[:CIKIS]->(d1)
MERGE (s5)-[:VARIS]->(d6)

RETURN 'Kurulum tamamlandı' AS mesaj;
