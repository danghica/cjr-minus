WITH counts AS (
    SELECT wordid, synsetid, COUNT(*) AS n
    FROM senses
    GROUP BY wordid, synsetid
), finalists AS (
    SELECT c.wordid AS word_id,
           COUNT(*) AS total_synsets,
           SUM(c.n) AS total_senses,
           COUNT(DISTINCT syn.domainid) AS distinct_domains,
           COUNT(DISTINCT syn.posid) AS distinct_posids,
           MAX(c.n * 4294967296 + (4294967295 - c.synsetid)) AS top
    FROM counts AS c
    JOIN synsets AS syn USING (synsetid)
    GROUP BY c.wordid
    HAVING total_synsets >= 2 AND distinct_domains >= 2 AND total_senses >= 2
    ORDER BY total_senses DESC, total_synsets DESC, distinct_domains DESC, word_id
    LIMIT 500
)
SELECT word_id, w.word, total_synsets, total_senses, distinct_domains, distinct_posids,
       4294967295 - (top % 4294967296) AS top_synsetid,
       top / 4294967296 AS top_synset_sense_count
FROM finalists
JOIN words AS w ON w.wordid = finalists.word_id
ORDER BY total_senses DESC, total_synsets DESC, distinct_domains DESC, word_id;
