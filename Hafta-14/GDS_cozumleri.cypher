// Öğretim elemanı – GDS karşılaştırması, yalnızca GDS kurulu ortamda çalıştırılır.
// AuraDB'de GDS yoksa bu dosya ÇALIŞTIRILMAZ. Her sorguyu ayrı çalıştırın.

// 0. Versiyon kontrolü
RETURN gds.version() AS Surum;

// 0a. Projeksiyon. Tek sefer çalıştırın. Bu veri setinde tüm istasyonlar
// en az bir ilişkinin başlangıcı veya sonudur; izole düğüm yoktur.
MATCH (a:Lab14Istasyon)-[r:LAB14_AKIS]->(b:Lab14Istasyon)
WITH gds.graph.project('novamak14',a,b,
    {relationshipProperties:r { .sure }}) AS g
RETURN g.graphName AS Graf, g.nodeCount AS Dugum, g.relationshipCount AS Iliski;

// 1a. Çıkış derecesi (NATURAL)
CALL gds.degree.stream('novamak14',{orientation:'NATURAL'})
YIELD nodeId,score
RETURN gds.util.asNode(nodeId).kod AS Kod,score AS Cikis
ORDER BY Cikis DESC,Kod;

// 1b. Giriş derecesi (REVERSE)
CALL gds.degree.stream('novamak14',{orientation:'REVERSE'})
YIELD nodeId,score
RETURN gds.util.asNode(nodeId).kod AS Kod,score AS Giris
ORDER BY Giris DESC,Kod;

// 2. Dijkstra - pozitif ağırlıklı minimum taşıma süresi
MATCH (a:Lab14Istasyon {kod:'A'}),(f:Lab14Istasyon {kod:'F'})
CALL gds.shortestPath.dijkstra.stream('novamak14',
     {sourceNode:a,targetNodes:[f],relationshipWeightProperty:'sure'})
YIELD totalCost,nodeIds
RETURN [id IN nodeIds | gds.util.asNode(id).kod] AS Guzergah,
       size(nodeIds)-1 AS IliskiSayisi,totalCost AS ToplamSure;

// 3. WCC - ilişki yönünden bağımsız bölge analizi
CALL gds.wcc.stream('novamak14')
YIELD nodeId,componentId
WITH componentId,gds.util.asNode(nodeId).kod AS kod
ORDER BY kod
RETURN componentId AS Bolge,collect(kod) AS Istasyonlar,count(*) AS IstasyonSayisi
ORDER BY IstasyonSayisi DESC,Bolge;

// 4. Node Similarity - ağırlıksız Jaccard, giden komşular
// topK: 20, tüm küçük ağdaki adayları kapsar; pozitif çiftleri bir kez göster.
CALL gds.nodeSimilarity.stream('novamak14',
     {similarityMetric:'JACCARD',topK:20,similarityCutoff:0.000000001})
YIELD node1,node2,similarity
WITH gds.util.asNode(node1).kod AS Istasyon1,
     gds.util.asNode(node2).kod AS Istasyon2,similarity
WHERE Istasyon1 < Istasyon2
RETURN Istasyon1,Istasyon2,similarity AS Jaccard
ORDER BY Jaccard DESC,Istasyon1,Istasyon2;

// 5. Bellekteki projeksiyonu kaldır (veri tabanı içeriği silinmez).
CALL gds.graph.drop('novamak14');
