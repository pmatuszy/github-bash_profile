-- =============================================================================
-- login.sql - SQL*Plus startup script (Oracle 19c, Unix/Linux)
-- =============================================================================
-- Version history (newest first)
--
-- v.1.83- 2026.11.27 - added ~190 column formats for popular views (sessions/waits,
--                        SQL, users/privs, objects/indexes/constraints, storage/ASM,
--                        redo/archivelog/FRA/RMAN/Data Guard, parameters/scheduler/
--                        long ops/CDB-PDB). Formats are global by column name.
--                      linesize now follows terminal width - 1 (via stty), with
--                        fallback to 180 when no TTY is available
--                      prompt now shows user@db:container PRIVILEGE>
--                        (con_name only on 12c+, falls back to user@db> otherwise)
--                      added set numwidth 15, null '~', sqlblanklines on,
--                        exitcommit off
--                      removed duplicate "col status" (a10), single definition a13
--                      OBJECT_NAME intentionally kept at a30
-- v.1.82- 2026.10.15 - make statistics_level=all opt-in; report errors; streamline session info
-- v.1.81- 2019.12.03 - added various column formatting
-- v.1.6 - 2019.11.29 - setting statistics_level to all only on mounted instance, butify the code
--                      added alert.log location for the connected instance only for db versions > 9
-- v.1.5 - 2019.11.28 - added column formating for variations of bytes column
-- v.1.4 - 2019.11.21 - if we connect to not mounted db (eg. ASM instance we don't throw errors (added PLSQL block)
--                      new COL definitions for CDB_REGISTRY query
-- v.1.3 - 2019.11.20 - added longer formats for columns shown with SQL Plus "show parameter" command
--                      added colsep
-- v.1.2 - 2019.11.15 - added database_role to see during logon
--                      startup time with HH24:MI:SS and host_name a bit wider a20-->a25
-- v.1.1 - more elegant way of starting login.sql
-- =============================================================================

-- def _start=start   -- Windows
def _start=firefox -- Unix/Linux
-- def _start=open -- MacOS

def _delete="rm -f"
-- def _delete="del "

-- def tempdir=%ORACLE_HOME%\tmp
def tempdir=/tmp

set sqlprompt "&_user' @ '&_connect_identifier> "
-- define _editor=notepad
define _editor=vi

set serveroutput off size 1000000 format wrapped

-- set truncate after linesize on
set truncate on

set trimspool on
                -- Allows trailing blanks at the end of each spooled line.
                -- This does not affect terminal output */

set long 500000
set longchunksize 10000000

                -- Set the maximum width (in chars) for displaying and copying LONG values.

-- change linesize to match terminal width - 1 (Unix/Linux)
-- 180 is the fallback if the terminal size can't be detected
set linesize 180
define _linesize=150

set termout off
def lsfile=&tempdir/ls_&_user..sql
host echo "set linesize 180" > &lsfile
host stty size </dev/tty 2>/dev/null | awk 'NF==2{print "set linesize " $2-1}' >> &lsfile
@&lsfile
host &_delete &lsfile
undef lsfile
set termout on

set pagesize  100
define _pagesize=60

-- larger arraysize for faster fetching of data
-- note that arraysize can affect outcome of experiments
-- like buffer gets for select statements etc.
set arraysize 500

-- to have less garbage on screen
-- If verify is on, SQL*Plus prints two lines for each substituted variable
set verify off
-- to trim trailing spaces from spool files
set trimspool on

-- to trim trailing spaces from screen output
set trimout on

-- don't use tabs instead of spaces for "wide blanks"
-- this can mess up the vertical column locations in output
set tab off

-- this makes describe command better to read and more
-- informative in case of complex datatypes in columns
set describe depth 1 linenum on indent on

-- extra handy settings
-- wider default for NUMBER columns
set numwidth 15
-- makes NULLs visible
set null '~'
-- allow blank lines inside pasted SQL
set sqlblanklines on
-- don't auto-commit on exit
set exitcommit off

---------------------------------------------
-- lets check if instance is up and running
-- (C) by Kicusek King
def var_up_and_running='off'
col up_and_running new_value var_up_and_running

set termout off
select case when dummy='X' then 'on' else 'off' end as up_and_running from dual;

set termout &var_up_and_running

---------------------------------------------

set time on
                -- Display the time at the command prompt.
SET PAUSE     OFF
                --  .. press return at end of each page
set COLSEP '|'

col plan_plus_exp format a80 justify center
col global_name new_value gname justify center
col bytes/1024/1024 format 999g999 justify center
col bytes/1024/1024/1024 format 999g999 justify center
col "BYTES(M)" format 999G999D0 justify center
col bytes format 999G999G999G999G999
col controlfile format a80 justify center
col datafile format a40 justify center
col density format 999G999G999D999999 justify center
col file_name format a80 justify center heading 'file name'
col "File Name" format a50 justify center
col "Free(M)" format 999G999D0 justify center
col group# format 99999 justify center
col is_recovery_dest_file format a21 justify center
col logfile format a60 justify center
col member format a60 justify center
col name format a50 justify center heading 'Name'
col owner format a20 justify center heading 'Owner'
col retention format a20 justify center
col segment_name format a40 justify center
col segment_type format a20 justify center
col "Size(M)" format 999G999D0 justify center
col snap_interval format a20 justify center
col tablespace_name format a20 justify center heading 'Tablespace Name'
col "Tablespace Name" format a20 justify center
col "%Used" format a11 justify center
col "Used(M)" format 999G999D0 justify center

col host_name format a25 justify center
col instance_name format a13 justify center
col InstName format a13 justify center
col inst# format 99 justify center
col status format a13 justify center
col thread# format 99 justify center
col active_state format a12 justify center

col cpu_used format a16 justify center heading "CPU used"
col elapsed_time format a16 justify center heading "Elapsed Time"
col begin_interval_time format a25 justify center
col end_interval_time format a25 justify center
col directory_path format a80 justify center
col network_name format a40
col path format a120 justify center
col filename format a80 justify center

--- nice formating for select CON_ID, COMP_ID, comp_name, schema, status, version from CDB_REGISTRY order by 1,2; (PGM)
col comp_id format a8 justify center
col comp_name format a34 justify center
col schema format a12 justify center
col version format a12 justify center
col con_id format 99 justify center

-- nice formating for select * from table(dbms_xplan.display_cursor()); (PGM)
col plan_table_output format a160

col sysdate format a19 justify center
col systimestamp format a26 justify center

-- SQL Plus show parameter columns width (PGM)
col name_col_plus_show_param format a40 justify center
col type format a20 justify center
col value_col_plus_show_param format a80 justify center

col group_number format 9999 heading 'Group|Number' justify center
col disk_number format 9999 heading 'Disk|Number' justify center
col library format a15 justify center
col force_logging format a8 heading 'Force|Logging' justify center
col open_mode format a10 heading 'Open|Mode' justify center

col dbid format 9999999999 justify center
col scn format 999G999G999G999G999 justify center
col platform_name format a33  justify center

col IDX_OWNER format a30 justify center
col IDX_NAME format a30 justify center
col IDX_TABLE format a30 justify center
col IDX_COLUMNS format a30 justify center
col PAR_NAME format a30 justify center
col PAR_VALUE format a40 justify center
col PRE_NAME format a30 justify center
col PRE_OBJECT format a30 justify center
col PRV_PREFERENCE format a30 justify center
col PRV_ATTRIBUTE format a30 justify center
col SPW_WORD format a20 justify center
col TIME format a27 justify center
col OBJECT_NAME format a30
col SUBOBJECT_NAME format a30
col USERNAME format a20
col SID format 9999
col SERIAL# format 9999999
col CLUSTER_NAME format a20
col WINDOW_NAME format a30
col CLIENT_NAME format a30

-------------------------------------------------------------------------------
-- v.1.83 additions
-- NOTE: column formats are global by column name, not per view
-------------------------------------------------------------------------------

-- Sessions and waits (V$SESSION, V$SESSION_WAIT, V$ACTIVE_SESSION_HISTORY)
col osuser                 format a15
col machine                format a30
col program                format a40 truncated
col module                 format a30 truncated
col action                 format a30 truncated
col terminal               format a15
col client_info            format a30
col service_name           format a25
col schemaname             format a20
col sql_id                 format a13
col prev_sql_id            format a13
col event                  format a40 truncated
col wait_class             format a15
col state                  format a19
col blocking_session       format 99999
col final_blocking_session format 99999
col last_call_et           format 999G999G999
col seconds_in_wait        format 999G999G999
col logon_time             format a19
col sql_exec_start         format a19
col spid                   format a8
col pname                  format a8
col lmode                  format 99
col request                format 99
col ctime                  format 999G999G999
col id1                    format 999999999999
col id2                    format 999999999999

-- SQL (V$SQL, V$SQLAREA, V$SQL_PLAN)
col sql_text               format a100 truncated
col parsing_schema_name    format a20
col plan_hash_value        format 9999999999
col child_number           format 9999
col executions             format 999G999G999G999
col buffer_gets            format 999G999G999G999G999
col disk_reads             format 999G999G999G999
col rows_processed         format 999G999G999G999
col first_load_time        format a19
col last_active_time       format a19
col operation              format a30
col options                format a30
col object_node            format a12
col cost                   format 999G999G999
col cardinality            format 999G999G999G999

-- Users, privileges, roles
col account_status         format a20
col default_tablespace     format a20
col temporary_tablespace   format a20
col profile                format a20
col authentication_type    format a8
col password_versions      format a14
col oracle_maintained      format a6
col expiry_date            format a19
col lock_date              format a19
col created                format a19
col grantee                format a30
col grantor                format a30
col granted_role           format a30
col privilege              format a40
col admin_option           format a6
col grantable              format a6
col default_role           format a6
col resource_name          format a30
col limit                  format a20

-- Objects, tables, indexes, constraints, columns
col object_type            format a23
col object_id              format 99999999999
col data_object_id         format 99999999999
col last_ddl_time          format a19
col table_name             format a30
col index_name             format a30
col index_type             format a20
col column_name            format a30
col column_id              format 999
col column_position        format 999
col data_type              format a20
col data_length            format 99999
col data_precision         format 999
col data_scale             format 999
col nullable               format a8
col constraint_name        format a30
col constraint_type        format a4
col r_constraint_name      format a30
col num_rows               format 999G999G999G999
col blocks                 format 999G999G999G999
col last_analyzed          format a19
col partition_name         format a30
col uniqueness             format a10
col partitioned            format a11
col degree                 format a6
col compression            format a12
col logging                format a7
col text                   format a100 truncated
col line                   format 999999
col position               format 9999
col attribute              format a9
col message_number         format 9999999

-- Storage (DBA_DATA_FILES, DBA_TABLESPACES, V$DATAFILE, ASM)
col file_id                   format 9999
col file#                     format 9999
col ts#                       format 9999
col autoextensible            format a6
col maxbytes                  format 999G999G999G999G999
col user_bytes                format 999G999G999G999G999
col contents                  format a9
col block_size                format 99999
col extent_management         format a10
col segment_space_management  format a8
col bigfile                   format a7
col encrypted                 format a9
col online_status             format a14
col creation_time             format a19
col checkpoint_change#        format 99999999999999999999
col total_mb                  format 999G999G999
col free_mb                   format 999G999G999
col usable_file_mb            format 999G999G999
col redundancy                format a10
col failgroup                 format a30
col header_status             format a12
col mount_status              format a8
col mode_status               format a7

-- Redo, archivelogs, FRA, RMAN, Data Guard
col sequence#                 format 999999999
col first_change#             format 99999999999999999999
col next_change#              format 99999999999999999999
col first_time                format a19
col completion_time           format a19
col archived                  format a8
col applied                   format a8
col deleted                   format a7
col members                   format 99
col file_type                 format a25
col percent_space_used        format 990D99
col percent_space_reclaimable format 990D99
col space_limit               format 999G999G999G999G999
col space_used                format 999G999G999G999G999
col space_reclaimable         format 999G999G999G999G999
col input_type                format a13
col time_taken_display        format a12
col input_bytes_display       format a10
col output_bytes_display      format a10
col output_device_type        format a10
col dest_name                 format a20
col destination               format a40
col target                    format a10
col error                     format a50
col unit                      format a30
col time_computed             format a20
col datum_time                format a20

-- Parameters, scheduler, long ops, CDB/PDB
col display_value             format a60
col isdefault                 format a9
col ismodified                format a10
col issys_modifiable          format a9
col description               format a60 truncated
col job_name                  format a30
col job_action                format a50 truncated
col enabled                   format a7
col repeat_interval           format a40
col last_start_date           format a35
col next_run_date             format a35
col failure_count             format 99999
col additional_info           format a60 truncated
col opname                    format a30
col target_desc               format a30
col sofar                     format 999G999G999G999
col totalwork                 format 999G999G999G999
col time_remaining            format 999G999G999
col message                   format a80 truncated
col pdb_name                  format a20
col con_name                  format a20
col snap_id                   format 9999999
col startup_time              format a19
col total_waits               format 999G999G999G999
col time_waited               format 999G999G999G999
col time_waited_micro         format 999G999G999G999G999
col average_wait              format 999G999G999D99

-------------------------------------------------------------------------------

-- nicer looking output (PGM)
-- colsep is optional, but it makes output look like sqlite which is easier to parse using scripts.
set colsep " | "

set feedback off
set timing off

set termout off
alter session set nls_date_format='YYYY_MM_DD-HH24_MI_SS';
-- spool C:\praca\Pawel\instantclient\logs\&_connect_identifier._&_USER._&_DATE..log
alter session set nls_date_format='YYYY.MM.DD_HH24:MI:SS';
set termout on

set feedback on
set timing on
                -- display timing statistics for each SQL command or PL/SQL block run.

-- here we gonna log in to the database and print the banner

set timing off
set feedback off
set termout on

col A heading "Database Name"     format A14 justify center
col B heading "Archive Log Mode"  format A16 justify center
col C heading "Open Mode"         format A10 justify center

set serveroutput on
set termout &var_up_and_running
declare
    name           varchar(32);
    log_mode       varchar(32);
    open_mode      varchar(32);
    instance_name  varchar(32);
    instance_role  varchar(32);
    database_role  varchar(32);
    temp           varchar(32);
    alert_log_loc  varchar(130);
    diag_dest      varchar(100);
    version        int;

  begin
    select substr(version,1,instr(version,'.',1,1)-1) into version from v$instance;
    if ( version > 9) then
      select VALUE into diag_dest FROM v$diag_info WHERE NAME='Diag Trace';
      select instance_name into instance_name from v$instance;
      dbms_output.put_line('####################### ALERT.LOG location #################################');
      dbms_output.put_line(diag_dest||'/alert_'||instance_name||'.log');
      dbms_output.put_line('############################################################################');
      dbms_output.put_line ('');
      dbms_output.put_line ('');
    end if;
    select open_mode into name from v$database d;
    -- if we get here it means that we can select from v$database - in other case execution would be put to EXCEPTION section
    select d.name a, d.log_mode b, d.open_mode c, i.instance_name, i.instance_role,d.database_role
       into name,log_mode,open_mode,instance_name,instance_role,database_role
    from v$database d, v$instance i;
    dbms_output.put_line('Database Name  | Archive Log Mode | Open Mode  | INSTANCE_NAME | INSTANCE_ROLE      | DATABASE_ROLE');
    dbms_output.put_line('-------------- | ---------------- | ---------- | ------------- | ------------------ | -------------------------');
    dbms_output.put_line(rpad(name,14)||' | '||rpad(log_mode,16)||' | '||rpad(open_mode,10)||' | '||rpad(instance_name,13)||' | '||rpad(instance_role,18)||' | '||rpad(database_role,22));
    dbms_output.put_line ('');
    dbms_output.put_line ('alter session set statistics_level=all;');
    dbms_output.put_line ('');

    -- Enable manually when collecting diagnostic execution statistics:
    -- alter session set statistics_level=all;

  exception
    when others then
      if sqlcode != -1507 then
        dbms_output.put_line(
          'Could not display database startup information: ' || sqlerrm
        );
      end if;
end;
/

set termout off
set trimspool on
-------------------------------------------------------------------------------
-- prompt: user@db:container PRIVILEGE>
-- (con_name only exists on 12c+, so it is guarded with a CASE)
define gname=idle
column global_name new_value gname

select lower(user) || '@' ||
       substr(global_name,1,decode ( dot,0, length(global_name),dot-1) ) ||
       case
         when (select to_number(substr(version,1,instr(version,'.')-1)) from v$instance) >= 12
         then ':' || sys_context('userenv','con_name')
       end global_name
from (select global_name, instr(global_name,'.') dot from global_name);
set sqlprompt '&gname &_privilege> '
-------------------------------------------------------------------------------
set termout off
alter session set nls_date_format='YYYY.MM.DD HH24:MI:SS';
alter session set nls_timestamp_format ='YYYY.MM.DD HH24:MI:SS.FF6';
alter session set nls_timestamp_tz_format='YYYY.MM.DD HH24:MI:SS.FF6';

set termout on

-- host title "&_user' @ '&_connect_identifier>"

set timing off
set feedback off
set heading off

set termout on

set timing on
set feedback on
set heading on

-- choose version_full (18c+) or version (older) without parse errors
def _ver_col=version
col ver_col noprint new_value _ver_col

set termout off
select case
         when to_number(substr(version, 1, instr(version, '.') - 1)) >= 18
         then 'version_full'
         else 'version'
       end ver_col
from v$instance;
set termout &var_up_and_running


-- the Who am I script

def   mysid="NA"
def _i_spid="NA"
def _i_cpid="NA"
def _i_opid="NA"
def _i_inst="NA"
def _i_host="NA"
def _i_user="&_user"
def _i_conn="&_connect_identifier"

col i_username head username format a12 justify center
col i_sid head sid for a5 new_value mysid justify center
col i_serial head serial# for a7 new_value _i_serial justify center
col i_cpid head cpid for a5 new_value _i_cpid justify center
col i_spid head spid for a5 new_value _i_spid justify center
col i_opid head opid for a5 new_value _i_opid justify center
col i_host_name head host_name for a25 new_value _i_host justify center
col i_instance_name head inst_name for a10 new_value _i_inst justify center
col i_ver head version for a12 justify center
col i_startup_day head started for a17 justify center
col _i_user noprint new_value _i_user justify center
col _i_conn noprint new_value _i_conn justify center
col i_myoraver noprint new_value myoraver justify center

set feedback off
set timing off

set termout &var_up_and_running

select
        s.username                      i_username,
        i.instance_name i_instance_name,
        i.host_name                     i_host_name,
        to_char(s.sid)                  i_sid,
        to_char(s.serial#)              i_serial,
        i.&_ver_col                     i_ver,
        substr(substr(vver.banner, instr(vver.banner, 'Release ')+8),
                        1,
                        instr(substr(vver.banner, instr(vver.banner, 'Release ')+8),'.')-1)
         i_myoraver,
        to_char(startup_time, 'YYYYMMDD HH24:MI:SS') i_startup_day,
        p.spid                          i_spid,
        trim(to_char(p.pid))            i_opid,
        s.process                       i_cpid,
        s.saddr                         saddr,
        p.addr                          paddr,
        lower(s.username) "_i_user",
        upper('&_connect_identifier') "_i_conn"
from
        v$session s,
        v$instance i,
        v$process p,
        (select banner from v$version where rownum = 1) vver
where
        s.paddr = p.addr
and
        sid = (select sid from v$mystat where rownum = 1);

-- Windows CMD.exe specific stuff

-- host title &_i_user@&_i_conn [sid=&mysid ser#=&_i_serial spid=&_i_spid inst=&_i_inst host=&_i_host cpid=&_i_cpid opid=&_i_opid]
-- host doskey /exename=sqlplus.exe desc=set lines 80 sqlprompt ""$Tdescribe $*$Tset lines 299 sqlprompt "SQL> "

prompt

set feedback on
set timing on

-- short xterm title
-- host echo -ne "\033]0;&_i_user@&_i_inst sid=&mysid,&_i_serial spid=&_i_spid \007"
-- long xterm title
-- host echo -ne "\033]0;host=&_i_host inst=&_i_inst sid=&mysid ser#=&_i_serial spid=&_i_spid cpid=&_i_cpid opid=&_i_opid\007"


def myopid=&_i_opid
def myspid=&_i_spid
def mycpid=&_i_cpid

-- undef _i_spid _i_inst _i_host _i_user _i_conn _i_cpid

set termout on
