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















select 
utl_http.request('http://localhost:8080/ords/ha/dml/musteriler/') 
from dual;

declare
    v_url       VARCHAR2(500);
    v_method    VARCHAR2(10) := 'GET';
    v_req       utl_http.req;
    v_res       utl_http.resp;
    v_buffer    clob;
    v_body      clob := NULL;
begin
    v_url := 'http://localhost:8080/ords/ha/dml/musteriler/';
    -- Set connection.
    v_req := utl_http.begin_request(v_url, v_method);
   --utl_http.set_authentication(v_req, 'username','password');
    utl_http.set_header(v_req, 'content-type', 'application/json'); 
    --utl_http.set_header(v_req, 'Content-Length', length(v_body));
    -- Invoke REST API.
    utl_http.write_text(v_req, v_body);
    -- Get response.
    v_res := utl_http.get_response(v_req);
    begin
        loop
            utl_http.read_line(v_res, v_buffer);
            -- Write buffer to Console
            --dbms_output.put_line(v_buffer); 
            -- **
            FOR REC IN (
                SELECT X.wcustomer_id,X.wfull_name
                    FROM JSON_TABLE(v_buffer,'$.items[*]' COLUMNS 
                                    wcustomer_id NUMBER       PATH '$.customer_id',
                                    wfull_name   VARCHAR2(50) PATH '$.full_name'
                         )X) 
             LOOP
                DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------');
                DBMS_OUTPUT.PUT_LINE('M.No=' || REC.wcustomer_id || ', M.Adı=' || REC.wfull_name);
             END LOOP;
             DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------');
             --**
       end loop;
       utl_http.end_response(v_res); 
       exception
          when utl_http.end_of_body then
               utl_http.end_response(v_res);
   end;
end;










-- Read Web-Service API Using APEX_WEB_SERVICE

DECLARE
    v_url           VARCHAR2(500);
    v_method        VARCHAR2(10) := 'GET';
    v_response      CLOB;
    v_buffer        CLOB;
    v_buffer_size   NUMBER := 32000;
    v_offset        NUMBER := 1;
    v_say           NUMBER := 0;

BEGIN
    -- DBMS_OUTPUT.ENABLE(buffer_size => NULL);

    v_url := 'http://localhost:8080/ords/ha/dml/musteriler/';

    -- REST API bağlantısını kur ve isteği gönder.
    v_response := APEX_WEB_SERVICE.MAKE_REST_REQUEST(
        p_url         => v_url,
        p_http_method => v_method,
        p_username    => NULL,
        p_password    => NULL,
        p_body        => NULL
    );

    -- API yanıtını oku.
    BEGIN
        LOOP
            DBMS_LOB.READ(
                lob_loc => v_response,
                amount  => v_buffer_size,
                offset  => v_offset,
                buffer  => v_buffer
            );

            -- Yanıtı ekrana yazdırmak için:
            -- DBMS_OUTPUT.PUT_LINE(v_buffer);

            v_offset := v_offset + v_buffer_size;

            -- JSON verisini ayrıştır.
            FOR REC IN (
                SELECT
                    X.wcustomer_id,
                    X.wfull_name
                FROM JSON_TABLE(
                    v_buffer,
                    '$.items[*]'
                    COLUMNS (
                        wcustomer_id NUMBER       PATH '$.customer_id',
                        wfull_name   VARCHAR2(50) PATH '$.full_name'
                    )
                ) X
            )
            LOOP
                DBMS_OUTPUT.PUT_LINE(
                    'M.No='  || REC.wcustomer_id ||
                    ', M.Adı=' || REC.wfull_name
                );
            END LOOP;

        END LOOP;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;
    END;

END;
/



SELECT * FROM CUSTOMERS ORDER BY CUSTOMER_ID DESC;


declare
    v_req       utl_http.req;
    v_res       utl_http.resp;
    v_buffer    varchar2(4000); 
    v_body      varchar2(4000);
    v_cust_id   NUMBER 		  := 991;
    v_full_name	VARCHAR2(255)     := 'HUSEYIN';
    v_mail      VARCHAR2(255)     := 'huseyinaydinn@gmail.com';
begin 
    v_body := '{"cust_id": '||v_cust_id||', 
                "name": "'||v_full_name||'", 
                "email": "'||v_mail||'"}';
    -- Set connection.
    v_req := utl_http.begin_request('http://localhost:8080/ords/ha/dml/musteriler/', 'POST');
   -- utl_http.set_authentication(v_req, 'your_username','your_password');
    utl_http.set_header(v_req, 'content-type', 'application/json'); 
    utl_http.set_header(v_req, 'Content-Length', length(v_body));
    
    dbms_output.put_line(v_body);
   
    -- Invoke REST API.
    utl_http.write_text(v_req, v_body);
  
    -- Get response.
    v_res := utl_http.get_response(v_req);
    begin
        loop
            utl_http.read_line(v_res, v_buffer);
            -- Write buffer To Console
            dbms_output.put_line(v_buffer);
        end loop;
        utl_http.end_response(v_res);
    exception
        when utl_http.end_of_body then
            utl_http.end_response(v_res);
    end;
end;



declare
    v_req       utl_http.req;
    v_res       utl_http.resp;
    v_buffer    varchar2(4000); 
    v_body      varchar2(4000);
    v_cust_id   NUMBER            := 991;
    v_full_name	VARCHAR2(255)     := 'HUSEYINCE';
    v_mail      VARCHAR2(255)     := 'huseyinaydii@gmail.com';
begin    
    v_body := '{"cust_id": '||v_cust_id||', 
                "name": "'||v_full_name||'", 
                "email": "'||v_mail||'"}';
    -- Set connection.
    v_req := utl_http.begin_request('http://localhost:8080/ords/ha/dml/musteriler/', 'PUT');
   -- utl_http.set_authentication(v_req, 'your_username','your_password');
    utl_http.set_header(v_req, 'content-type', 'application/json'); 
    utl_http.set_header(v_req, 'Content-Length', length(v_body));
    
    dbms_output.put_line(v_body);
   
    -- Invoke REST API.
    utl_http.write_text(v_req, v_body);
  
    -- Get response.
    v_res := utl_http.get_response(v_req);
    begin
        loop
            utl_http.read_line(v_res, v_buffer);
            -- Write buffer To Console
            dbms_output.put_line(v_buffer);
        end loop;
        utl_http.end_response(v_res);
    exception
        when utl_http.end_of_body then
            utl_http.end_response(v_res);
    end;
end;

declare
    v_req         utl_http.req;
    v_res         utl_http.resp;
    v_buffer      varchar2(4000); 
    v_body        varchar2(4000);
    v_cust_id     NUMBER            := 991;
 --   v_full_name VARCHAR2(255)     := 'YASEMINCE';
 --  v_mail       VARCHAR2(255)     := 'huseyinaydin@gmail.com';
begin    
    v_body := '{"cust_id": '||v_cust_id||'}';
      -- Set connection.
    v_req := utl_http.begin_request('http://localhost:8080/ords/ha/dml/musteriler/', 'DELETE');
   -- utl_http.set_authentication(v_req, 'your_username','your_password');
    utl_http.set_header(v_req, 'content-type', 'application/json'); 
    utl_http.set_header(v_req, 'Content-Length', length(v_body));
    
    dbms_output.put_line(v_body);
   
    -- Invoke REST API.
    utl_http.write_text(v_req, v_body);
  
    -- Get response.
    v_res := utl_http.get_response(v_req);
    begin
        loop
            utl_http.read_line(v_res, v_buffer);
            -- Write buffer To Console
            dbms_output.put_line(v_buffer);
        end loop;
        utl_http.end_response(v_res);
    exception
        when utl_http.end_of_body then
            utl_http.end_response(v_res);
    end;
end;