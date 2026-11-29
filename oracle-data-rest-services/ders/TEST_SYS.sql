BEGIN
	DBMS_NETWORK_ACL_ADMIN.CREATE_ACL (
        acl => 'webservis1.xml',
        description => 'Allow access',
        principal => 'APEX_240200',  -- --> BU BİR KULLANICIDIR! APEX KURULU ISE GELİR
        is_grant => TRUE,
        privilege => 'connect'
    );
	COMMIT;
END;
/

SELECT * FROM DBA_USERS ORDER BY USERNAME; // TUM KULLANICILARI LİSTELER, APEX_240200 KULLANICISI VAR MI BAKTIK.

BEGIN
DBMS_NETWORK_ACL_ADMIN.ASSIGN_ACL (
	acl => 'webservis1.xml',
	host => 'localhost',
	lower_port => NULL,
	upper_port => NULL); -- 
	COMMIT;
END;
/

BEGIN
	DBMS_NETWORK_ACL_ADMIN.ADD_PRIVILEGE(
	acl => 'webservis1.xml',
	principal => 'APEX_240200',  
	is_grant => true,
	privilege => 'connect');
	COMMIT;
END;
/

BEGIN
DBMS_NETWORK_ACL_ADMIN.ADD_PRIVILEGE(
	acl => 'webservis1.xml',
	principal => 'APEX_240200',  
	is_grant => true,
	privilege => 'resolve');
COMMIT;
END;
/

BEGIN
DBMS_NETWORK_ACL_ADMIN.ADD_PRIVILEGE(
	acl => 'webservis1.xml',
	principal => 'HUSEYIN',  
	is_grant => true,
	privilege => 'connect');
	COMMIT;
END;
/

BEGIN
	DBMS_NETWORK_ACL_ADMIN.ADD_PRIVILEGE(
	acl => 'webservis1.xml',
	principal => 'HUSEYIN',  
	is_grant => true,
	privilege => 'resolve');
	COMMIT;
END;
/

SELECT * FROM DBA_NETWORK_ACLS;
SELECT * FROM DBA_NETWORK_ACL_PRIVILEGES;

grant execute on utl_http to HUSEYIN;
grant execute on dbms_lock to HUSEYIN;