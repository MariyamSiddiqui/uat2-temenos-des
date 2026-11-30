CREATE OR REPLACE FUNCTION GETPARTITIONS(pConfigurationId VARCHAR2)  
  RETURN INTEGER
  RESULT_CACHE
IS
  partitions INTEGER;
BEGIN
  BEGIN
    SELECT TO_NUMBER(PROPERTY_VALUE) INTO partitions
      FROM TAFJ_CONFIGURATION
        WHERE CONFIGURATION_ID = pConfigurationId
          AND PROPERTY_KEY = 'temn.cache.f.data.events.partition.size';
    RETURN partitions;
    EXCEPTION
      WHEN no_data_found THEN
        RETURN 1;
  END;
END;$

CREATE OR REPLACE FUNCTION GETPARTITIONID(pConfigurationId IN VARCHAR2 DEFAULT 'EventStreamingConf')
  RETURN INTEGER
IS
  partitionID INTEGER;
  partitions INTEGER;
BEGIN
  partitions := GETPARTITIONS(pConfigurationId);
  BEGIN
    SELECT MOD(partition_seq.nextval,partitions)+1 INTO partitionID
      FROM DUAL;
    RETURN partitionID; 
    EXCEPTION
      WHEN no_data_found THEN
        NULL;
  END;
END;$