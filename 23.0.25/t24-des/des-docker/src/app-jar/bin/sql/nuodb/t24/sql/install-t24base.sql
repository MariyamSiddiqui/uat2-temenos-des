-- Create T24 base table for DES docker DEV environment

CREATE TABLE TAFJ_VOC (
    RECID                     VARCHAR(255) PRIMARY KEY,
    XMLRECORD                 STRING,
    ORCLFILENAME              VARCHAR(300),
    ORCLDICTNAME              VARCHAR(300),
    ISBLOB                    VARCHAR(1),
    ISRIGHTJUSTIFIED          VARCHAR(1),
    ISREADONLY                VARCHAR(1),
    ASSOCIATED                VARCHAR(70),
    PDATEALIAS                VARCHAR(70),
    OTHERATTRIBUTES           VARCHAR(4000),
    TABLEID                   INTEGER NOT NULL UNIQUE
);

-- DES configuration staging table
CREATE TABLE F_EB_DES_CONFIG (
    RECID                     VARCHAR(255) NOT NULL,
    XMLRECORD                 STRING,
    CONSTRAINT F_EB_DES_CONFIG_PK PRIMARY KEY (RECID)
);

CREATE TABLE F_IF_INTEGRATION_FL002 (
    RECID                     VARCHAR(255) PRIMARY KEY,
    XMLRECORD                 STRING
);

CREATE TABLE F_RR_XSD_EVENTS (
    RECID                     VARCHAR(255) PRIMARY KEY,
    XMLRECORD                 STRING
);

-- Function to extract a specific value from a dynamic array
CREATE FUNCTION extractValueJS( sVar STRING, fm INTEGER, vm INTEGER) RETURNS STRING LANGUAGE JAVA EXTERNAL 'T24:com.temenos.dbi.nuodb.Functions.extractValueJS';

Insert into TAFJ_VOC (RECID,ORCLFILENAME, ORCLDICTNAME, ISBLOB, ISRIGHTJUSTIFIED, ISREADONLY, ASSOCIATED, PDATEALIAS, OTHERATTRIBUTES, TABLEID) values ('F.IF.INTEGRATION.FLOW.CATALOG', 'F_IF_INTEGRATION_FL002', 'D_F_IF_INTEGRATION_001', 'X', 'N', 'N', null, null, null, 1);
