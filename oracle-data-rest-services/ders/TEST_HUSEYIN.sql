SHOW USER;

CREATE OR REPLACE PROCEDURE get_customer_xml (
	p_cust_id1 IN CUSTOMERS.customer_id%type,
	p_cust_id2 IN CUSTOMERS.customer_id%type) IS
	l_clob CLOB;
BEGIN

  SELECT XMLELEMENT("musteriler",
           XMLAGG(
             XMLELEMENT("musteri",
               XMLFOREST(c.customer_id AS "musteri_no",
                         c.email_address AS "eposta",
                         c.full_name AS "musteri_adi"
               )
             )
           )
         ).getClobVal()
  INTO   l_clob
  FROM   CUSTOMERS c
  WHERE  c.customer_id BETWEEN p_cust_id1 and p_cust_id2;
  OWA_UTIL.mime_header('text/xml');  
  HTP.print(l_clob);

END;
/







BEGIN
  ORDS.define_module(
    p_module_name    => 'service_xml',
    p_base_path      => 'service_xml/',
    p_items_per_page => 0);
    
  ORDS.define_template(
   p_module_name    => 'service_xml',
   p_pattern        => 'musteriler/:cust_id1/:cust_id2');

  ORDS.define_handler(
    p_module_name    => 'service_xml',
    p_pattern        => 'musteriler/:cust_id1/:cust_id2',
    p_method         => 'GET',
    p_source_type    => ORDS.source_type_plsql,
    p_source         => 'BEGIN 
			   get_customer_xml(:cust_id1,:cust_id2);
			 END;',
    p_items_per_page => 0);
    
  COMMIT;
END;
/



CREATE OR REPLACE PACKAGE CUSTOMER_DML AS
	PROCEDURE insert_customer (
		p_cust_id IN customers.customer_id%type, 
		p_email IN customers.email_address%type, 
		p_name IN customers.full_name%type);

	PROCEDURE update_customer (
		p_cust_id IN customers.customer_id%type, 
		p_email IN customers.email_address%type, 
		p_name IN customers.full_name%type);

	PROCEDURE delete_customer (
		p_cust_id IN customers.customer_id%type);
END;
/

CREATE OR REPLACE PACKAGE BODY CUSTOMER_DML IS
	PROCEDURE insert_customer (
		p_cust_id IN customers.customer_id%type, 
		p_email IN customers.email_address%type, 
		p_name IN customers.full_name%type) IS
	BEGIN
		INSERT INTO CUSTOMERS (
			customer_id, email_address,full_name) 
			VALUES
			(p_cust_id, p_email, p_name);
		EXCEPTION WHEN OTHERS THEN
			htp.print(sqlerrm);
	END;

	PROCEDURE update_customer (
		p_cust_id IN customers.customer_id%type, 
		p_email IN customers.email_address%type, 
		p_name IN customers.full_name%type) IS
	BEGIN
		UPDATE CUSTOMERS SET
			email_address = p_email,
			full_name     = p_name
		WHERE customer_id = p_cust_id;
		EXCEPTION WHEN OTHERS THEN
			htp.print(sqlerrm);
	END;

	PROCEDURE delete_customer (
		p_cust_id IN customers.customer_id%type) IS
	BEGIN
		DELETE FROM CUSTOMERS 
			WHERE customer_id = p_cust_id;
		EXCEPTION WHEN OTHERS THEN
			htp.print(sqlerrm);
	END;
END;
/

BEGIN
  ORDS.define_module(
    p_module_name    => 'dml',
    p_base_path      => 'dml/',
    p_items_per_page => 0);

  ORDS.define_template(
   p_module_name    => 'dml',
   p_pattern        => 'musteriler/');

-- *** GET (Select Data)
   ORDS.define_handler(
    p_module_name    => 'dml',
    p_pattern        => 'musteriler/',
    p_method         => 'GET',
    p_source_type    => ORDS.source_type_collection_feed,
    p_source         => 'SELECT * FROM customers',
    p_items_per_page => 0);

-- *** POST (Insert Data)
  ORDS.define_handler(
    p_module_name    => 'dml',
    p_pattern        => 'musteriler/',
    p_method         => 'POST',
    p_source_type    => ORDS.source_type_plsql,
    p_source         => 'BEGIN
                           CUSTOMER_DML.insert_customer(
				p_cust_id    => :cust_id,
                                p_email    => :email,
                                p_name     => :name);
                         END;',
    p_items_per_page => 0);

-- *** PUT (Update Data)
 ORDS.define_handler(
    p_module_name    => 'dml',
    p_pattern        => 'musteriler/',
    p_method         => 'PUT',
    p_source_type    => ORDS.source_type_plsql,
    p_source         => 'BEGIN
                           CUSTOMER_DML.update_customer(
				p_cust_id    => :cust_id,
                                p_email    => :email,
                                p_name     => :name);
                         END;',
    p_items_per_page => 0);

-- *** DELETE (Delete Data)
  ORDS.define_handler(
    p_module_name    => 'dml',
    p_pattern        => 'musteriler/',
    p_method         => 'DELETE',
    p_source_type    => ORDS.source_type_plsql,
    p_source         => 'BEGIN
                           CUSTOMER_DML.delete_customer(
				p_cust_id    => :cust_id);
                         END;',
    p_items_per_page => 0);

  COMMIT;
END;
/

SELECT * FROM CUSTOMERS ORDER BY CUSTOMER_ID DESC;