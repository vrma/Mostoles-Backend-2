/* 
	Las Sentencias Compuestas (Compound Statements) se encuentran en: 
    https://dev.mysql.com/doc/refman/9.7/en/sql-compound-statements.html 
    
    A compound statement is a block that can contain other blocks; 
    declarations for variables, condition handlers, and cursors;
    and flow control constructs such as loops and conditional tests.
*/

/* 
	Estructuras de Control (Flow Control Constructs). 

	Sentencias para el Control del Flujo de Ejecucion de un Script (Conjunto de 
    sentencias de SQL que tiene relacion entre ellas)
    
    1- Sentencias Condicionales, que como su nombre indica, evaluan una condicion
    , es decir, una expresion que tiene como resultado un valor buleano (boolean), 
    verdadero o falso, para que la ejecucion del script continue por una via u otra.
    
		- IF-THEN-ELSE
        
        La sintaxis: 
        
        IF search_condition THEN statement_list
			[ELSEIF search_condition THEN statement_list] ...
			[ELSE statement_list]
		END IF
        
        A modo de ejemplo vamos a crear la funcion: SimpleCompare, que esta en la 
        documentacion oficial: 
        https://dev.mysql.com/doc/refman/9.7/en/if.html
        
        Como la funcion no utiliza sentencias de SQL, mejor crear
        una base de datos aparte:
*/

drop database if exists test;
create database test;
use test;

DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `SimpleCompare`(n int, m int) RETURNS varchar(20) CHARSET utf8mb4
    NO SQL
BEGIN
	declare s varchar(20);
    
    if n > m then 
		
			set s = "Hola Pepito";
			set s = '>';

	elseif n = m then 
		set s = '=';
	else 
		set s = '<';
	end if;
    
    set s = concat(n, ' ', s, ' ', m);
    
	RETURN s;
END$$
DELIMITER ;

/* Llamada de la funcion: */
select `test`.`SimpleCompare`(10, 5);
select `test`.`SimpleCompare`(10, 10);
select `test`.`SimpleCompare`(5, 10);

/* Sentencia Condicional CASE, que es una alternativa a la sentencia IF-THEN-ELSE
recomendable cuando hay que evaluar muchas condiciones

https://dev.mysql.com/doc/refman/9.7/en/case.html

A modo de ejemplo:

Definir el siguiente SP que muestra un mensaje en relacion con el dia de la semana
que se recibe como parametro 

¿Por que no creamos una funcion? 

En este caso podriamos haber creado una funcion porque solamente se devuelve un resultado,
si fueramos a devolver mas de un resultado entonces si que un SP habria sido lo mejor.

*/

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `case_example`(in dayOfWeek varchar(50), out message varchar(100))
BEGIN
	declare dia varchar(50) default " ";
    
    set dia = dayOfWeek;
    
    case dia
		when "Lunes" then set message = "Hoy es lunes";
        when "Martes" then set message = "Hoy es Martes";
        when "Miercoles" then set message = "Hoy es Miercoles";
        when "Jueves" then set message = "Hoy es Juernes, los nuevos viernes";
        when "Viernes" then set message = "Hoy es Viernes y el cuerpo lo sabe";
        else set message = "Es fin de semana, si?";
    end case;
END$$
DELIMITER ;

set @dia = "Viernes";

CALL `test`.`case_example`(@dia, @result);

select @result;

/* 
	EJERCICIO # 1 del Viernes 27 de Noviembre.

	Crear una funcion que reciba como parametro un fecha y le extraiga el dia de la semana
    y muestre un mensaje en dependencia del dia de la semana en cuestion, es decir, muy 
    similar al SP case_example
*/

-- Solucion de Eduardo

DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `ejercicio1`(fecha VARCHAR(20)) RETURNS varchar(100) CHARSET utf8mb4
    DETERMINISTIC
BEGIN
    DECLARE dia VARCHAR(50) DEFAULT " ";
    DECLARE idioma_actual VARCHAR(20);
    DECLARE diaSemana VARCHAR(100);

    SET idioma_actual = (SELECT @@lc_time_names);
    SET @@lc_time_names = 'es_ES';
    SET dia = DAYNAME(fecha);

    CASE dia
        WHEN "Lunes" THEN SET diaSemana = "Hoy es Lunes";
        WHEN "Martes" THEN SET diaSemana = "Hoy es Martes";
        WHEN "Miercoles" THEN SET diaSemana = "Hoy es Miercoles";
        WHEN "Jueves" THEN SET diaSemana = "Hoy es Juernes, los nuevos viernes";
        WHEN "Viernes" THEN SET diaSemana = "Hoy es Viernes y el cuerpo lo sabe";
        ELSE SET diaSemana = "Es fin de semana, si?";
    END CASE;

    SET @@lc_time_names = idioma_actual;

    RETURN diaSemana;
END$$
DELIMITER ;

-- Solucion de Vivian
DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `Mensaje del Dia`(fecha DATE) RETURNS varchar(100) CHARSET utf8mb4
DETERMINISTIC
BEGIN
declare message varchar(100);

case dayofweek(fecha)
when "1" then set message = "Hoy es Domigo";
when "2" then set message = "Hoy es Lunes";
when "3" then set message = "Hoy es Martes";
when "4" then set message = "Hoy es Miercoles";
when "5" then set message = "Hoy es Jueves";
when "6" then set message = "Hoy es Viernes";
when "7" then set message = "Hoy es Sabado";
end case;
RETURN message;
END$$
DELIMITER ;

/* Sentencias/Intrucciones Repetitivas o bucles. Estas sentencias, como su nombre indica, posibilitan
ejecutar un grupo de sentencias mientras se cumpla, o hasta que se cumpla una condicion determinada, 
o se deje de cumplir 

1- LOOP
2- REPEAT
3- WHILE */

/* LOOP

Sintaxis: 

[begin_label:] LOOP
    statement_list
END LOOP [end_label]

A modo de ejemplo: 

Crear un SP que incremente el valor de un parametro de entrada hasta que se 
alcance el valor de 10 */

use test;

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `doiterate`(p1 int)
BEGIN
	label1: loop
		set p1 = p1 + 1;
        if p1 < 10 then
			iterate label1;
		end if;
        leave label1;
    end loop label1;
    set @xxx = p1;
END$$
DELIMITER ;

set @p11 = 2;
CALL `test`.`doiterate`(@p11);

select @xxx;

/* Otro ejemplo del LOOP 

Crear un SP que incremente el valor de un contador hasta que se alcance un valor tope que tambien 
se recibe como parametro, la suma acumulada sera un parametro de salida del SP */

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_bucle_loop`(in tope int, out suma int)
BEGIN
	declare contador int default 0;
    
    set contador = 1;
    set suma = 0;
    
    bucle: loop
		if contador > tope then
			leave bucle;
		end if;
        -- Concepto de acumulador
        set suma = suma + contador;
        set contador = contador + 1;
    end loop bucle;
END$$
DELIMITER ;

set @tope = 10;
CALL `test`.`ejemplo_bucle_loop`(@tope, @suma);
select @suma;

/* Sentencia de bucle REPEAT

Sintaxis: 

[begin_label:] REPEAT
    statement_list
UNTIL search_condition
END REPEAT [end_label]

A modo de ejemplo: 

El mismo SP anterior, pero con REPEAT en lugar de LOOP */

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_bucle_repeat`(in tope int, out suma int)
BEGIN
	declare contador int;
    
    set contador = 1;
    set suma = 0;
    
    repeat
		set suma = suma + contador;
        set contador = contador + 1;
	until contador > tope	
    end repeat;
END$$
DELIMITER ;

CALL `test`.`ejemplo_bucle_repeat`(@tope, @suma);
select @suma;

/* Sentencia WHILE 

Sintaxis: 

[begin_label:] WHILE search_condition DO
    statement_list
END WHILE [end_label]
*/

/* A modo de ejemplo, el mismo SP */

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `ejemplo_bucle_while`(in tope int, out suma int)
BEGIN
	declare contador int;
    set contador = 1;
    set suma = 0;
    
    while contador <= tope do
		set suma = suma + contador;
        set contador = contador + 1;
    end while;
END$$
DELIMITER ;

CALL `test`.`ejemplo_bucle_while`(@tope, @suma);
select @suma;









