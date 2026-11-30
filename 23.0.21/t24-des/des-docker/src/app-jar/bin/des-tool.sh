#!/bin/bash -e
# --------------------------------------------------------------
# - Script to run the DES des-tools utility.
# -
# - Arguments:
# -       build                                           Build this tool for the specified environment variables
# -       install                                         Install everything with default t24 environment settings
# -       install-tap                                     Populates stream db and des-config with stage-des-config-direct configuration
# -       stage-des-config                                stage the des config properties
# -       help                                            Show available commands
# -
# - Environment variables:
# -       DES_STREAM_VENDOR         Type of streaming platform: kafka|kinesis|eventhub|eventhub-multiplenamespace (default: kafka).
# -       DES_DATABASE_VENDOR       Type of database: oracle|h2|nuodb|sqlserver|postgresql (default: h2).
# -       DES_KEYSTORE_FILE         Keystore file holding database connection details (default: src/main/resources/h2/t24.keystore)
# -       DES_TOOL_KEYSTORE_FILE    Same as DES_KEYSTORE_FILE but takes precedence if specified
# -       DES_TOOL_JAVA_OPTIONS     Pass additional JVM options
# -       IGNITE_KEYSTORE_PASSWORD  IGNITE keystore password (default: 3jyh?=%_baT)
# --------------------------------------------------------------
if [ -z "$LOCAL_HOSTNAME" ]; then export LOCAL_HOSTNAME=`hostname` ;fi
if [ -z "$IGNITE_KEYSTORE_PASSWORD" ]; then export IGNITE_KEYSTORE_PASSWORD=3jyh?=%_baT ;fi
if [ -z "$DES_STREAM_VENDOR" ]; then export DES_STREAM_VENDOR=kafka ;fi
if [ -z "$DES_DATABASE_VENDOR" ]; then export DES_DATABASE_VENDOR=h2 ;fi
if [ -z "$DES_BUILD_HOME" ]; then export DES_BUILD_HOME="$(pwd)/../des-build" ;fi
if [ ! -d "$DES_BUILD_HOME" ]; then export DES_BUILD_HOME="$(pwd)/des-build" ;fi
if [ ! -d "$DES_BUILD_HOME" ]; then export DES_BUILD_HOME="$(pwd)" ;fi
if [ -z "$DES_DOCKER_HOME" ]; then export DES_DOCKER_HOME="$(pwd)/../des-docker" ;fi
if [ ! -d "$DES_DOCKER_HOME" ]; then export DES_DOCKER_HOME="$(pwd)/.." ;fi
if [ ! -d "$DES_DOCKER_HOME" ]; then export DES_DOCKER_HOME="$(pwd)" ;fi
if [ -z "$TEMN_DES_COMPONENT_LOG" ]; then export TEMN_DES_COMPONENT_LOG=error ;fi
if [ -z "$TEMN_DES_ROOT_LOG" ]; then export TEMN_DES_ROOT_LOG=ERROR ;fi

echo "TEMN_DES_COMPONENT_LOG $TEMN_DES_COMPONENT_LOG"
echo "TEMN_DES_ROOT_LOG $TEMN_DES_ROOT_LOG"

if [ -n "$DES_KEYSTORE_FILE_TEMPLATE" ]; then
	export _DES_KEYSTORE_FILE_TEMPLATE=$DES_KEYSTORE_FILE_TEMPLATE
else
	export _DES_KEYSTORE_FILE_TEMPLATE=$DES_BUILD_HOME/src/main/resources/keystore/$DES_DATABASE_VENDOR/t24.keystore.template
fi
if [ -n "$DES_TOOL_KEYSTORE_FILE" ]; then
    export _DES_KEYSTORE_FILE=$DES_TOOL_KEYSTORE_FILE
elif [ -n "$DES_KEYSTORE_FILE" ]; then
    if [ -f "$DES_KEYSTORE_FILE" ]; then
        export _DES_KEYSTORE_FILE=$DES_KEYSTORE_FILE
    else
        export _DES_KEYSTORE_FILE=$(pwd)/$DES_KEYSTORE_FILE
    fi
else
    export _DES_KEYSTORE_FILE=$DES_BUILD_HOME/src/main/resources/keystore/$DES_DATABASE_VENDOR/t24.keystore
fi

if [[ $DES_DATABASE_VENDOR == 'postgresql' ]]; then
	export _DES_TOOL_JAVA_OPTIONS="$DES_TOOL_JAVA_OPTIONS -Dtemn.des.db.sql.script.statement.separator=#"
else
	export _DES_TOOL_JAVA_OPTIONS="$DES_TOOL_JAVA_OPTIONS -Dtemn.des.db.sql.script.statement.separator=$"
fi

if [[ $@ == 'build' ]]; then
    echo "Building DES components for stream=$DES_STREAM_VENDOR database=$DES_DATABASE_VENDOR keystore=$_DES_KEYSTORE_FILE"
    if [ ! -d "$DES_DOCKER_HOME/3rdParty/$DES_STREAM_VENDOR" ]; then mvn -f $DES_DOCKER_HOME/pom-3rdparty.xml -B -U package -P $DES_STREAM_VENDOR ;fi
    if [ ! -d "$DES_DOCKER_HOME/3rdParty/$DES_DATABASE_VENDOR" ]; then mvn -f $DES_DOCKER_HOME/pom-3rdparty.xml -B -U package -P $DES_DATABASE_VENDOR ;fi
    mvn -f $DES_DOCKER_HOME/pom.xml -B -U clean install -Dstream=$DES_STREAM_VENDOR -Ddatabase=$DES_DATABASE_VENDOR -Dkeystore-file="$_DES_KEYSTORE_FILE" -Ddes-build-home="$DES_BUILD_HOME"
elif [[ $@ == 'install' ]] || [[ $@ == 'install-MC' ]]; then
    echo "------------------------------------------ Populating T24 DB ----------------------------------------------------------------"
    java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-t24db $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/t24/sql/install.sql
	  java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-t24db $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/t24/sql/install-multi-company.sql
	  if ! [[ $DES_DATABASE_VENDOR == 'h2' ]]; then
	    java -Dhostname=$LOCAL_HOSTNAME $_DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-t24db $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/t24/sql/install-triggers.sql
	  fi;
	echo "------------------------------------------ Populating Stream DB -------------------------------------------------------------"
    java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-streamdb $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/stream/sql/install.sql
    echo "------------------------------------------ Installing DES config ------------------------------------------------------------"
    java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar stage-des-config $DES_BUILD_HOME/src/main/resources/des-config/des-$DES_STREAM_VENDOR-t24.properties $DES_STREAM_VENDOR
    if [[ $DES_STREAM_VENDOR == 'kinesis' ]]; then
		if ! [[ $CLOUD_DEPLOYMENT == 'aws' ]]; then
			echo "------------------------------------------ Creating Kinesis streams --------------------------------------------------------"
			java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar create-kinesis-streams
		fi;
    fi
elif [[ $@ == 'install-tap' ]]; then
	echo "------------------------------------------ Populating Stream DB -------------------------------------------------------------"
    java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-streamdb $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/stream/sql/install.sql
    echo "------------------------------------------ Installing DES config ------------------------------------------------------------"
    java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar stage-des-config-direct $DES_BUILD_HOME/src/main/resources/des-config/des-$DES_STREAM_VENDOR-t24.properties $DES_STREAM_VENDOR
elif [[ $@ == 'stage-des-config' ]]; then
    echo "------------------------------------------ Installing DES config ------------------------------------------------------------"
    java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar stage-des-config $DES_BUILD_HOME/src/main/resources/des-config/des-$DES_STREAM_VENDOR-t24.properties $DES_STREAM_VENDOR
elif [[ $@ == 'install-HA' ]]; then
	echo "------------------------------------------ Populating T24 DB ----------------------------------------------------------------"
	java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-t24db $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/t24/sql/install.sql
	java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-t24db $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/t24/sql/install-multi-company.sql
	if ! [[ $DES_DATABASE_VENDOR == 'h2' ]]; then
	  java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-t24db $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/t24-ha/sql/install-ha.sql
	  java -Dhostname=$LOCAL_HOSTNAME $_DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-t24db $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/t24/sql/install-functions.sql
	  java -Dhostname=$LOCAL_HOSTNAME $_DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-t24db $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/t24/sql/install-triggers.sql
	  java -Dhostname=$LOCAL_HOSTNAME $_DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-t24db $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/t24/sql/install-triggers-multi-company.sql
	fi;
	echo "------------------------------------------ Populating Stream DB -------------------------------------------------------------"
	java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-streamdb $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/stream/sql/install.sql
	if ! [[ $DES_DATABASE_VENDOR == 'h2' ]]; then
	  java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar run-sql-streamdb $DES_BUILD_HOME/src/db/$DES_DATABASE_VENDOR/stream-ha/sql/install-ha.sql
	fi;
	echo "------------------------------------------ Installing DES config ------------------------------------------------------------"
		java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar stage-des-config $DES_BUILD_HOME/src/main/resources/des-config/des-$DES_STREAM_VENDOR-t24-HA.properties $DES_STREAM_VENDOR-t24-HA
    if [[ $DES_STREAM_VENDOR == 'kinesis' ]]; then
        if ! [[ $CLOUD_DEPLOYMENT == 'aws' ]]; then
			echo "------------------------------------------ Creating Kinesis streams --------------------------------------------------------"
			java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar create-kinesis-streams
		fi
    fi
elif [[ $1 == 'create-keystore' ]]; then
	echo ------------------------------------------------Creating Keystore File --------------------------------------------------------------
	mvn dependency:copy@download-app-jars
	java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar create-keystore -keystoretype JCEKS -keystorepassword $IGNITE_KEYSTORE_PASSWORD -file $_DES_KEYSTORE_FILE -sourcefile $_DES_KEYSTORE_FILE_TEMPLATE
else
    java -Dhostname=$LOCAL_HOSTNAME $DES_TOOL_JAVA_OPTIONS -jar $DES_DOCKER_HOME/src/app-jar/des-tool-exec.jar $@
fi