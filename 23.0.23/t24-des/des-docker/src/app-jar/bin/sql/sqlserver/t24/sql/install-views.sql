--Temporary file to install views in sqlserver until CI is fixed.
GO
CREATE VIEW V_F_RR_XSD_EVENTS_DES AS
  SELECT
    a.RECID,
    a.XMLRECORD.value('data(/row/c1)[1]', 'NVARCHAR(max)') "FROM_DATE",
    a.XMLRECORD.value('data(/row/c2)[1]', 'NVARCHAR(max)') "TO_DATE",
	a.XMLRECORD.value('data(/row/c3)[1]', 'NVARCHAR(max)') "TABLE_NAME",
    a.XMLRECORD.value('data(/row/c4)[1]', 'NVARCHAR(max)') "XSD",
	a.XMLRECORD.value('data(/row/c5)[1]', 'NVARCHAR(max)') "COMPANY",
	a.XMLRECORD.value('data(/row/c6)[1]', 'NVARCHAR(max)') "FILE_TYPE",
    a.XMLRECORD.value('data(/row/c7)[1]', 'NVARCHAR(max)') "SOURCE_TABLE_NAME",
	a.XMLRECORD.value('data(/row/c8)[1]', 'NVARCHAR(max)') "SNAPSHOT_FLAG",
	a.XMLRECORD.value('data(/row/c9)[1]', 'NVARCHAR(max)') "SNAPSHOT_CHILD_FLAG",
	a.AVRO_CONVERSION_STATUS
  FROM F_RR_XSD_EVENTS a;
GO
