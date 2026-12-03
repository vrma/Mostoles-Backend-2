/*

PASO 1 - Modifica la tabla alumnos del ejercicio anterior (Cursores - Ejercicio 1) para añadir una nueva columna email. 
Una vez que hemos modificado la tabla necesitamos asignarle una dirección de correo electrónico de forma automática.

PASO 2 - Escriba un procedimiento llamado crear_email que dados los parámetros de entrada:
nombre, apellido1, apellido2 y dominio, cree una dirección de email y la devuelva como salida.

Procedimiento: crear_email

Entrada:
nombre (cadena de caracteres)
apellido1 (cadena de caracteres)
apellido2 (cadena de caracteres)
dominio (cadena de caracteres)

Salida:
email (cadena de caracteres)

devuelva una dirección de correo electrónico con el siguiente formato:

El primer carácter del parámetro nombre.
Los tres primeros caracteres del parámetro apellido1.
Los tres primeros caracteres del parámetro apellido2. -- SI ES NULL, PONER UNA VARIABLE PARA QUE DEVUELVA UN CAMPO VACIO 
El carácter @. 
El dominio pasado como parámetro.

-- concat + LEFT O SUBSTRING

PASO 3 - Ahora escriba un procedimiento que permita crear un email para todos los alumnmos que ya existen en la tabla. 
Para esto será necesario crear un procedimiento llamado
actualizar_columna_email que actualice la columna email de la tabla alumnos. 
Este procedimiento hará uso del procedimiento crear_email que hemos creado en el paso
anterior */

use cursores;

-- PASO 1 
alter table `cursores`.`alumnos` add column `email` varchar(20) not null after `edad`;

table alumnos;

-- PASO 2

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `crear_email`(IN nombre VARCHAR(50), IN apellido1 VARCHAR(50),IN apellido2 VARCHAR(50),
 IN dominio VARCHAR(50), OUT email VARCHAR(100))
BEGIN
    SET email = LOWER( 
					CONCAT (LEFT(nombre, 1),
							LEFT(apellido1, 3),
                            IF (apellido2 IS NULL, '', LEFT(apellido2, 3)),
                            '@',
                            dominio)
					);
END$$
DELIMITER ;

CALL `cursores`.`crear_email`('Aroa','Anatoli',null,'gmail.com',@correo);
select @correo;

-- PASO 3

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_email`(in dominio varchar(50))
BEGIN
		-- declaramos las variables para los datos de cada fila
		declare done boolean default false;
        declare idAlumno int unsigned;
        declare nombreAlumno varchar(50);
        declare apellido1Alumno varchar(50);
        declare apellido2Alumno varchar(50);
        declare emailAlumno varchar(100);        
        -- declaramos el cursor para ver los datos de los alumnos
        declare cursor_email cursor for
			select id, nombre, apellido1, apellido2 from alumnos;
		-- declaramos el handler para que pare cuando no queden más filas cambiando el valor de done a = true (boolean)
        declare continue handler for not found set done = true;
        
        open cursor_email;

			bucle_alumno: loop		-- Leer los datos del alumno actual
				fetch cursor_email into idAlumno, nombreAlumno, apellido1Alumno, apellido2Alumno; -- solo para cada fila
				
				if done then
					leave bucle_alumno;
				end if; -- Salir del bucle si ya se recorrieron todos los registros
                
            CALL `cursores`.`crear_email`(nombreAlumno, apellido1Alumno, apellido2Alumno, dominio, @correo);  -- ponemos en esta llamada los datos que leemos en el fetch y nos va a poner en el update
			update alumnos set email = @correo where id = idAlumno;
            
			end loop bucle_alumno;

		close cursor_email;
        
END$$
DELIMITER ;


-- llamamos al procedimiento y comprobamos que se actualizan los datos correctamente
set @dominio = "yahoo.com";
call actualizar_columna_email(@dominio);
select id, nombre, apellido1, apellido2, email from alumnos;
