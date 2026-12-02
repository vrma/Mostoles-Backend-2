/*
	Vamos a utilizar el SP "actualizar_columna_edad"
    
*/
DELIMITER $$
CREATE DEFINER=`root`@`%` PROCEDURE `actualizar_columna_edad_en_el_marco_de_una_transaction`()
BEGIN
	declare idAlumno int unsigned;
    declare fechaNacimiento date;
	declare done boolean default false;
	declare cursor_1 cursor for select id, fecha_nacimiento from alumnos;
	declare continue handler for not found set done = true;
    declare exit handler for sqlexception, sqlwarning 
	begin
		rollback;
    end;
    
    
    open cursor_1;
    
    bucle: loop
		fetch cursor_1 into idAlumno, fechaNacimiento;
        
        if done then
			leave bucle;
        end if;
        
        start transaction;
        update alumnos set edad = calcular_edad(fechaNacimiento) where id = idAlumno;
        commit;
        
    end loop bucle;
    
    close cursor_1;
END$$
DELIMITER ;

table alumnos;
CALL `cursores`.`actualizar_columna_edad_en_el_marco_de_una_transaction`();
