CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    position VARCHAR(50),
    salary NUMERIC(10, 2)
);

CREATE TABLE employees_log (
    log_id SERIAL PRIMARY KEY,          
    employee_id INT,                    
    operation VARCHAR(10) NOT NULL,     
    old_data JSONB,                     
    new_data JSONB,                     
    change_time TIMESTAMP DEFAULT NOW() 
);

CREATE FUNCTION audit_employee_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (NEW.id, 'INSERT', NULL, to_jsonb(NEW));
        RETURN NEW;
		
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (NEW.id, 'UPDATE', to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;

    ELSIF (TG_OP = 'DELETE') THEN
        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (OLD.id, 'DELETE', to_jsonb(OLD), NULL);
        RETURN OLD;
        
    END IF;
    
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_audit_employees
    AFTER INSERT OR UPDATE OR DELETE ON employees 
    FOR EACH ROW             
    EXECUTE FUNCTION audit_employee_changes();

INSERT INTO employees (name, position, salary) 
VALUES ('Nguyễn Văn A', 'Developer', 30000000);

UPDATE employees
SET salary = 35000000
WHERE name = 'Nguyễn Văn A';

DELETE FROM employees
WHERE name = 'Nguyễn Văn A';

SELECT 
    employee_id, 
    operation, 
    old_data, 
    new_data, 
    change_time 
FROM 
    employees_log;