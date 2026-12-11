PREFIX uni: <http://university.org/ontology/>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>
SELECT ?professorName (GROUP_CONCAT(DISTINCT ?country; separator=", ") AS ?countries)
WHERE {
    ?professor uni:hasName ?professorName ;
               uni:role ?role ;
               uni:worksIn/uni:belongsTo/uni:locatedInCountry ?country .
    FILTER(STR(?role) = "Professor" || STR(?role) = "Full Professor" ||
           STRSTARTS(STR(?role), "Professor of ") ||
           STRSTARTS(STR(?role), "Full Professor of "))
    FILTER EXISTS {
        ?professor uni:worksIn/uni:belongsTo/uni:locatedInCountry ?euCountry .
        VALUES ?euCountry { EU_COUNTRIES }
    }
    ?professor uni:worksIn ?department .
    {
        SELECT ?department
        WHERE {
            ?student uni:role "Student" ;
                     uni:hasEnrollmentDate ?start ;
                     uni:isEnrolledIn/uni:isTaughtIn ?department .
            OPTIONAL { ?student uni:hasGraduationDate ?end }
            FILTER(?start <= "AS_OF"^^xsd:date &&
                   (!BOUND(?end) || ?end > "AS_OF"^^xsd:date))
        }
        GROUP BY ?department
        HAVING(COUNT(DISTINCT ?student) > MINIMUM)
    }
}
GROUP BY ?professorName
