/*
	Los cursores nos permiten almacenar un conjunto de registros de una o varias tablas relacionada
    en una estructura que podemos ir recorriendo de forma secuencial, es decir, registro a registro ir 
    realizando operaciones diferentes en dependencia del cumplimiento de determinadas condiciones.
    
    Propiedades de los cursores:
    
    - Asensitive: El servidor puede o no realizar una copia de la tabla resultante.
    - Read only: Son de solo lectura y No permiten actualizar los registros.
    - Nonscrollable: Solamente pueden ser recorridos en una direccion y no podemos saltarnos filas. 
                     Por lo general, son FORWARD ONLY
                     
	OPERACIONES CON LOS CURSORES:
    
    - Declarar el cursor DECLARE. El primer paso que tenemos que hacer para trabajar con un cursor es
    declararlo, la sintaxis para declarar un cursor es la siguiente:
    
    DECLARE cursor_name CURSOR FOR select_statement;
    
    -- Una vez declarado hay que abrirlo OPEN
    OPEN cursor_name;
    
    -- FETCH: Una vez que el cursor esta abierto podemos ir obteniendo cada una de las filas con FETCH,
       la sintaxis es la siguiente:
	FETCH [[NEXT] FROM] cursor_name INTO var_name [, var_name] ...
    
    Cuando se esta recorriendo un cursor y no quedan mas registros (filas) por recorrer se lanza el error
    NOT FOUND, que se corresponde con el valor SQLSTATE '02000'. Por lo cual cuando estemos trabajando con 
    cursores es necesario declarar un handler para manejar este error. La sintaxis seria la siguiente:
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND ... ;
    
    -- CLOSE. Cuando hemos terminado de trabajar con el cursor tenemos que cerrarlo.
    
*/

/* 
	Nuestro primer cursor. 

   Va a ir leyendo registros de dos tablas y va ir insertando en una tercera tabla en dependencia del 
   cumplimiento de determinas condiciones.
   
   El SP que contiene el cursor le vamos a llamar cursordemo1
   
*/ 

-- Paso 1
drop database if exists test_cursores;
create database test_cursores;
use test_cursores;

-- Paso 2
create table t1 (
	id int unsigned primary key,
    data varchar(16)
);

create table t2 ( i int unsigned );

create table t3 (data varchar(16), i int unsigned);

insert into t1 values (1, 'A'), (2, 'B');
 -- insert into t1 values (2, 'B');

insert into t2 values (10), (20);
-- insert into t2 values (20)

-- Comprobar que las tablas t1 y t2 tengan registros
table t1;
table t2;

-- Paso 3. Crear el SP

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `cursordemo1`()
BEGIN
	declare done int default false;
	declare a char(16);
    declare b, c int;
    declare cur1 cursor for select id, data from test_cursores.t1;
    declare cur2 cursor for select i from test_cursores.t2;
    -- El handler siguiente es para controlar que hacer cuando se llegue al final 
    -- de los cursores que se genera la condicion de error NOT FOUND
    -- Observar que el handler va a continuacion de la declaracion de los cursores
    declare continue handler for not found set done = true;
    
    open cur1;
    open cur2;
    
    read_loop: loop
		fetch cur1 into b, a;
        fetch cur2 into c;
        
        -- Comprobar si hemos llegado o no al final de algun cursor
        -- donde se generaria la condicion NOT FOUND
        if done then
			leave read_loop;
        end if;
        
        if b < c then
			insert into test_cursores.t3 values (a,b);
        else 
			insert into test_cursores.t3 values (a,c);
        end if;
    end loop read_loop;
    
    close cur1;
    close cur2;

END$$
DELIMITER ;

CALL `test_cursores`.`cursordemo1`();
table t3;

/* El mismo SP anterior, pero utilizando el bucle WHILE */

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `cursordemo2`()
BEGIN
	declare done int default false;
	declare a char(16);
    declare b, c int;
    declare cur1 cursor for select id, data from test_cursores.t1;
    declare cur2 cursor for select i from test_cursores.t2;
    -- El handler siguiente es para controlar que hacer cuando se llegue al final 
    -- de los cursores que se genera la condicion de error NOT FOUND
    -- Observar que el handler va a continuacion de la declaracion de los cursores
    declare continue handler for not found set done = true;
    
    open cur1;
    open cur2;
    
    while done = false do 
		fetch cur1 into b, a;
        fetch cur2 into c;
        
        -- Comprobar si hemos llegado o no al final de algun cursor
        -- donde se generaria la condicion NOT FOUND
        if not done then
			if b < c then
				insert into test_cursores.t3 values (a,b);
			else 
				insert into test_cursores.t3 values (a,c);
			end if;
        end if;
    end while;
    
    close cur1;
    close cur2;

END$$
DELIMITER ;

-- Truncar la tabla t3
truncate table t3;


call cursordemo2();
table t3;

/* Ejercicio # 1 del Martes 1 de diciembre 

   Crear SP cursordemo3 a partir de los anteriores, pero utilizando la sentencia de 
   bucle REPEAT UNTIL
*/


















