CREATE OR REPLACE FUNCTION GETPARTITIONS(pConfigurationId VARCHAR) 
	RETURNS INTEGER 
	AS $$
        DECLARE
                PARTITIONID integer;
        BEGIN
                SELECT PROPERTY_VALUE::text::int INTO PARTITIONID
                      FROM TAFJ_CONFIGURATION
                        WHERE CONFIGURATION_ID = pConfigurationId
                        AND PROPERTY_KEY = 'temn.cache.f.data.events.partition.size';
                RETURN PARTITIONID;
        END;
	$$ LANGUAGE plpgsql IMMUTABLE#
	
CREATE OR REPLACE FUNCTION GETPARTITIONID()
        RETURNS TRIGGER 
        AS $$
        DECLARE
                PARTITIONID integer;
                partitions integer;
                sequence_num integer;
                arg_config_id varchar;
        BEGIN
                arg_config_id := TG_ARGV[0];
                partitions := GETPARTITIONS(arg_config_id);
                BEGIN
                    SELECT nextval('partition_seq') INTO sequence_num;
                    SELECT mod(sequence_num, partitions)+1 INTO PARTITIONID; 
                    NEW.PARTITIONID := PARTITIONID; 
                    RETURN NEW;
                END;
        END;
$$ LANGUAGE plpgsql IMMUTABLE#
