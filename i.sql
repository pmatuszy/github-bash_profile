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

set colsep " | "

set feedback off
set timing off

select 
	s.username			    i_username, 
	i.instance_name	        i_instance_name, 
	i.host_name		  	    i_host_name, 
	to_char(s.sid) 			i_sid, 
	to_char(s.serial#)		i_serial, 
	i.&_ver_col             i_ver,
	substr(substr(vver.banner, instr(vver.banner, 'Release ')+8),
	 		1,
			instr(substr(vver.banner, instr(vver.banner, 'Release ')+8),'.')-1)
	 i_myoraver,
	to_char(startup_time, 'YYYYMMDD HH24:MI:SS') i_startup_day,
	p.spid				i_spid, 
	trim(to_char(p.pid))		i_opid, 
	s.process			i_cpid, 
	s.saddr				saddr, 
	p.addr				paddr,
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

--host title &_i_user@&_i_conn [sid=&mysid ser#=&_i_serial spid=&_i_spid inst=&_i_inst host=&_i_host cpid=&_i_cpid opid=&_i_opid]
--host doskey /exename=sqlplus.exe desc=set lines 80 sqlprompt ""$Tdescribe $*$Tset lines 299 sqlprompt "SQL> "

prompt

set feedback on
set timing on
    
-- short xterm title
-- host echo -ne "\033]0;&_i_user@&_i_inst sid=&mysid,&_i_serial spid=&_i_spid \007"
-- long xterm title
--host echo -ne "\033]0;host=&_i_host inst=&_i_inst sid=&mysid ser#=&_i_serial spid=&_i_spid cpid=&_i_cpid opid=&_i_opid\007"


def myopid=&_i_opid
def myspid=&_i_spid
def mycpid=&_i_cpid

-- undef _i_spid _i_inst _i_host _i_user _i_conn _i_cpid
