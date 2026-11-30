--DROP TABLE IF EXISTS TAFJ_CONFIGURATION;

CREATE TABLE IF NOT EXISTS TAFJ_CONFIGURATION (
    CONFIGURATION_ID          VARCHAR(255) NOT NULL,
    PROPERTY_KEY              VARCHAR(255) NOT NULL,
    PROPERTY_VALUE            VARCHAR(4000),
    DATE_MODIFIED             VARCHAR(255),
    USER_NAME                 VARCHAR(255) NOT NULL,
    CONSTRAINT TAFJ_CONFIGURATION_PK PRIMARY KEY (CONFIGURATION_ID, PROPERTY_KEY));
	
INSERT INTO TAFJ_CONFIGURATION (CONFIGURATION_ID, PROPERTY_KEY, PROPERTY_VALUE, DATE_MODIFIED, USER_NAME) VALUES ('EventStreamingConf', 'temn.cache.f.data.events.partition.size', '1', NULL, 'System');

-- ********** schema table related scripts**********
-- IF Flow Catalog table
ALTER TABLE "F_IF_INTEGRATION_FL002" ADD AVRO_CONVERSION_STATUS VARCHAR(10) DEFAULT NULL;

-- XSD table and view for config-installer to extract XSDs
ALTER TABLE "F_RR_XSD_EVENTS" ADD AVRO_CONVERSION_STATUS VARCHAR(10) DEFAULT NULL;


-- The below view has been commented, enable when TEXT column type is used 

-- CREATE OR REPLACE VIEW V_F_RR_XSD_EVENTS_DES AS
--  SELECT
--    t.RECID,
--    extractvaluejs(t.xmlrecord::text, 1, 0) AS FROM_DATE,
--    extractvaluejs(t.xmlrecord::text, 2, 0) AS TO_DATE,
--    extractvaluejs(t.xmlrecord::text, 3, 0) AS TABLE_NAME,
--    extractvaluejs(t.xmlrecord::text, 4, 0) AS XSD,
--    extractvaluejs(t.xmlrecord::text, 5, 0) AS COMPANY,
--    extractvaluejs(t.xmlrecord::text, 6, 0) AS FILE_TYPE,
--    extractvaluejs(t.xmlrecord::text, 7, 0) AS SOURCE_TABLE_NAME,
--    extractvaluejs(t.xmlrecord::text, 8, 0) AS SNAPSHOT_FLAG,
--    extractvaluejs(t.xmlrecord::text, 9, 0) AS SNAPSHOT_CHILD_FLAG,
--    t.AVRO_CONVERSION_STATUS
--  FROM "F_RR_XSD_EVENTS" t;


-- For PostgreSQL JSONB column type is default

  CREATE OR REPLACE VIEW V_F_RR_XSD_EVENTS_DES
 AS
 SELECT t.recid,
    t.xmlrecord::json ->> '1'::text AS FROM_DATE,
    t.xmlrecord::json ->> '2'::text AS TO_DATE,
    t.xmlrecord::json ->> '3'::text AS TABLE_NAME,
    t.xmlrecord::json ->> '4'::text AS XSD,
	t.xmlrecord::json ->> '5'::text AS COMPANY,
	t.xmlrecord::json ->> '6'::text AS FILE_TYPE,
	t.xmlrecord::json ->> '7'::text AS SOURCE_TABLE_NAME,
	t.xmlrecord::json ->> '8'::text AS SNAPSHOT_FLAG,
	t.xmlrecord::json ->> '9'::text AS SNAPSHOT_CHILD_FLAG,
    t.AVRO_CONVERSION_STATUS
   FROM "F_RR_XSD_EVENTS" t;
  
  
-- **************** DES related table scripts ***************

-- Data event table
-- For TAFC environment --> Update the XMLRECORD column type as BYTEA

CREATE TABLE IF NOT EXISTS "F_DATA_EVENTS" (
    RECID                     VARCHAR(255) NOT NULL,
    XMLRECORD                 VARCHAR,
    CREATEDTIME               TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PROCESSEDTIME             TIMESTAMP,
    PARTITIONID		          NUMERIC(3) DEFAULT 1,
    CONSTRAINT F_DATA_EVENTS_PK PRIMARY KEY (RECID)
);

CREATE TABLE IF NOT EXISTS "F_DATA_EVENTS_ILP" (
    RECID                     VARCHAR(255) NOT NULL,
    XMLRECORD                 VARCHAR,
    CREATEDTIME               TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PROCESSEDTIME             TIMESTAMP,
    PARTITIONID		          NUMERIC(3) DEFAULT 1,
    CONSTRAINT F_DATA_EVENTS_ILP_PK PRIMARY KEY (RECID)
);

ALTER TABLE "F_DATA_EVENTS" ADD COLUMN CREATEDTIME TIMESTAMP DEFAULT CURRENT_TIMESTAMP, ADD COLUMN PROCESSEDTIME TIMESTAMP, ADD COLUMN PARTITIONID NUMERIC(3) DEFAULT 1;
ALTER TABLE "F_DATA_EVENTS_ILP" ADD COLUMN  CREATEDTIME TIMESTAMP DEFAULT CURRENT_TIMESTAMP, ADD COLUMN PROCESSEDTIME TIMESTAMP, ADD COLUMN PARTITIONID NUMERIC(3) DEFAULT 1;

ALTER TABLE "F_DATA_EVENTS" ADD COLUMN TRACEID VARCHAR(255);
ALTER TABLE "F_DATA_EVENTS_ILP" ADD COLUMN TRACEID VARCHAR(255);


DROP SEQUENCE partition_seq;
CREATE SEQUENCE partition_seq INCREMENT BY 1 MAXVALUE 10000000 CYCLE CACHE 20;