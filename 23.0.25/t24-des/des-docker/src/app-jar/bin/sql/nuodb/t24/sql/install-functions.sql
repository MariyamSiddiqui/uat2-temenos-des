CREATE OR REPLACE FUNCTION GETPARTITIONS(pConfigurationId STRING)
       RETURNS INTEGER
       DETERMINISTIC
       LANGUAGE SQL
       SECURITY INVOKER
AS
   VAR partitionCount INTEGER = 1;
   try
       partitionCount = (SELECT PROPERTY_VALUE FROM TAFJ_CONFIGURATION WHERE CONFIGURATION_ID = pConfigurationId AND PROPERTY_KEY = 'temn.cache.f.data.events.partition.size');
   catch(error)
       partitionCount = 1;
   end_try;
   RETURN partitionCount;
END_FUNCTION;$

CREATE OR REPLACE FUNCTION GETPARTITIONID(pConfigurationId STRING)
       RETURNS INTEGER
       NOT DETERMINISTIC
       LANGUAGE SQL
       SECURITY INVOKER
AS
   VAR partitions INTEGER = GETPARTITIONS(pConfigurationId);
   VAR partitionId;
   try
       partitionId = (SELECT MOD(next value for partition_seq, partitions)+1 from DUAL);
   catch(error)
       partitionId = 1;
   end_try;
   RETURN partitionId;
END_FUNCTION;$
