-- Creacion de la base de datos cursores
drop schema if exists cursores;
create schema cursores;
use cursores;

drop table if exists alumnos;

CREATE TABLE `cursores`.`alumnos` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(45) NOT NULL,
  `apellido1` VARCHAR(45) NOT NULL,
  `apellido2` VARCHAR(45) NULL,
  `fecha_nacimiento` DATE NOT NULL,
  PRIMARY KEY (`id`));
  
-- Agregar 4 registros a la tabla
INSERT INTO `cursores`.`alumnos` (`nombre`, `apellido1`, `apellido2`, `fecha_nacimiento`) 
     VALUES ('Karol', 'Aleksy', 'Zbyrad', '1994-2-10'), 
		    ('Emanuel Alejandro', 'Lima', 'Soto', '1998-10-14'),
            ('Jhon Maro', 'Payan', 'Cuchala', '1995-01-25'),
			('Pedro Miguel', 'Ventocilla', 'Melendres', '1994-01-16');
            
table alumnos;            
  
ALTER TABLE `cursores`.`alumnos` 
ADD COLUMN `edad` INT NULL AFTER `fecha_nacimiento`;

-- function calcular_edad
DELIMITER $$
CREATE DEFINER=`root`@`%` FUNCTION `calcular_edad`(fecha date) RETURNS int
    DETERMINISTIC
BEGIN
	RETURN timestampdiff(year, fecha, curdate());
END$$
DELIMITER ;
 
-- Comprobando la funcion
set @fecha_de_nacimiento = '1963-1-22';

select `cursores`.`calcular_edad`(@fecha_de_nacimiento);

-- Creacion del SP actualizar_columna_edad

DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_edad`()
BEGIN
	declare idAlumno int unsigned;
    declare fechaNacimiento date;
	declare done boolean default false;
	declare cursor_1 cursor for select id, fecha_nacimiento from alumnos;
	declare continue handler for not found set done = true;
    
    open cursor_1;
    
    bucle: loop
		fetch cursor_1 into idAlumno, fechaNacimiento;
        
        if done then
			leave bucle;
        end if;
        
        update alumnos set edad = calcular_edad(fechaNacimiento) where id = idAlumno;
        
    end loop bucle;
    
    close cursor_1;
END$$
DELIMITER ;

CALL `cursores`.`actualizar_columna_edad`();
table alumnos;





  
  