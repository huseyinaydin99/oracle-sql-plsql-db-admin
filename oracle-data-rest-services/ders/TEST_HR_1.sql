SELECT * FROM EMPLOYEES2 WHERE EMPLOYEE_ID=300 ORDER BY EMPLOYEE_ID;

SELECT * FROM emp WHERE empno = 300

SELECT * FROM USER_ORDS_SCHEMAS;

BEGIN
  ORDS.enable_schema(
    p_enabled             => TRUE,
    p_schema              => 'HR',
    p_url_mapping_type    => 'BASE_PATH',
    p_url_mapping_pattern => 'ik',
    p_auto_rest_auth      => FALSE
  );
    
  COMMIT;
END;
/

BEGIN
  ORDS.define_module(
    p_module_name    => 'service_manual',
    p_base_path      => 'service_manual/',
    p_items_per_page => 0);
  
  ORDS.define_template(
   p_module_name    => 'service_manual',
   p_pattern        => 'calisanlar/');

  ORDS.define_handler(
    p_module_name    => 'service_manual',
    p_pattern        => 'calisanlar/',
    p_method         => 'GET',
    p_source_type    => ORDS.source_type_collection_feed,
    p_source         => 'SELECT * FROM employees2',
    p_items_per_page => 0);
    
  COMMIT;
END;
/


BEGIN
  ORDS.define_template(
     p_module_name    => 'service_manual',
     p_pattern        => 'calisanlar/:emp_id');

  ORDS.define_handler(
    p_module_name    => 'service_manual',
    p_pattern        => 'calisanlar/:emp_id',
    p_method         => 'GET',
    p_source_type    => ORDS.source_type_collection_feed,
    p_source         => 'SELECT * FROM employees2 
				WHERE employee_id = :emp_id',
    p_items_per_page => 0);
    
  COMMIT;
END;
/

BEGIN
ORDS.define_template(
   p_module_name    => 'service_manual',
   p_pattern        => 'calisanlar/:sal1/:sal2');

  ORDS.define_handler(
    p_module_name    => 'service_manual',
    p_pattern        => 'calisanlar/:sal1/:sal2',
    p_method         => 'GET',
    p_source_type    => ORDS.source_type_collection_feed,
    p_source         => 'SELECT * FROM employees2 
			WHERE salary between :sal1 and :sal2',
    p_items_per_page => 0);
    
  COMMIT;
END;
/





SELECT id, name, uri_prefix FROM user_ords_modules ORDER BY name;

SELECT id, module_id, uri_template FROM user_ords_templates
ORDER BY module_id;

SELECT id, template_id, source_type, method, source 
FROM   user_ords_handlers
ORDER BY id;












