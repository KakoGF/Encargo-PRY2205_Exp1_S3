-- ==================================================================================================== --
--                                                 CASOS                                                --
-- ==================================================================================================== --

-- ============================================== --
-- Caso 1: Listado de Clientes con Rango de Renta --
-- ============================================== --
SELECT
    
    TO_CHAR(c.numrut_cli, 'FM999G999G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') 
        || '-' || c.dvrut_cli                        AS "RUT Cliente",
    
    
    INITCAP(c.nombre_cli || ' ' || c.appaterno_cli || ' ' || c.apmaterno_cli) 
                                                     AS "Nombre Completo Cliente",
    
    
    c.direccion_cli                                  AS "Dirección Cliente",

    
    '$' || TO_CHAR(c.renta_cli, 'FM999G999G999', 'NLS_NUMERIC_CHARACTERS='',.''' )
                                                     AS "Renta Cliente",

    
        SUBSTR(LPAD(TO_CHAR(c.celular_cli), 9, '0'), 1, 2) || '-' ||
        SUBSTR(LPAD(TO_CHAR(c.celular_cli), 9, '0'), 3, 3) || '-' ||
        SUBSTR(LPAD(TO_CHAR(c.celular_cli), 9, '0'), 6, 4) 
                                                     AS "Celular Cliente",
        
    
    CASE
        WHEN c.renta_cli > 500000                     THEN 'TRAMO 1'
        WHEN c.renta_cli BETWEEN 400000 AND 500000    THEN 'TRAMO 2'
        WHEN c.renta_cli BETWEEN 200000 AND 399999    THEN 'TRAMO 3'
        ELSE                                               'TRAMO 4'
    END                                              AS "Tramo Renta Cliente"
FROM cliente c
WHERE c.celular_cli IS NOT NULL
  AND c.renta_cli BETWEEN &RENTA_MINIMA AND &RENTA_MAXIMA
ORDER BY
    "Nombre Completo Cliente" ASC;
    
-- ==================================================================================================== --
-- ================================================= --
-- Caso 2: Sueldo Promedio por Categoría de Empleado --
-- ================================================= --

SELECT
    ce.id_categoria_emp                                   AS "CODIGO_CATEGORIA",
    ce.desc_categoria_emp                                 AS "DESCRIPCION_CATEGORIA",
    COUNT(e.numrut_emp)                                   AS "CANTIDAD_EMPLEADOS",
    s.desc_sucursal                                       AS "SUCURSAL",

    '$' || TO_CHAR(
            ROUND(AVG(NVL(e.sueldo_emp,0)), 0),
            'FM999G999G999',
            'NLS_NUMERIC_CHARACTERS = '',.'''
         )                                                AS "SUELDO_PROMEDIO"

FROM empleado e,
     categoria_empleado ce,
     sucursal s
WHERE e.id_categoria_emp = ce.id_categoria_emp
  AND e.id_sucursal      = s.id_sucursal
GROUP BY
    ce.id_categoria_emp,
    ce.desc_categoria_emp,
    s.desc_sucursal
HAVING
    AVG(NVL(e.sueldo_emp,0)) > &SUELDO_PROMEDIO_MINIMO
ORDER BY
    AVG(NVL(e.sueldo_emp,0)) DESC;
    
-- ==================================================================================================== --
-- =============================================== --
-- Caso 3: Arriendo Promedio por Tipo de Propiedad --
-- =============================================== --   
SELECT
    p.id_tipo_propiedad                              AS "CODIGO_TIPO",

    CASE p.id_tipo_propiedad
        WHEN 'A' THEN 'CASA'
        WHEN 'B' THEN 'DEPARTAMENTO'
        WHEN 'C' THEN 'LOCAL'
        WHEN 'D' THEN 'PARCELA SIN CASA'
        WHEN 'E' THEN 'PARCELA CON CASA'
    END                                              AS "DESCRIPCION_TIPO",

    COUNT(*)                                         AS "TOTAL_PROPIEDADES",

    '$' || TO_CHAR(
            ROUND(AVG(NVL(p.valor_arriendo,0)), 0),
            'FM999G999G999',
            'NLS_NUMERIC_CHARACTERS = '',.'''
         )                                           AS "PROMEDIO_ARRIENDO",

    TO_CHAR(
        ROUND(AVG(NVL(p.superficie,0)), 2),
        'FM999G999D00',
        'NLS_NUMERIC_CHARACTERS = '',.'''
    )                                                AS "PROMEDIO_SUPERFICIE",

    '$' || TO_CHAR(
            ROUND(AVG(NVL(p.valor_arriendo,0) / NULLIF(p.superficie,0)), 0),
            'FM999G999G999',
            'NLS_NUMERIC_CHARACTERS = '',.'''
         )                                           AS "VALOR_ARRIENDO_M2",

    CASE
        WHEN AVG(NVL(p.valor_arriendo,0) / NULLIF(p.superficie,0)) < 5000 THEN 'Económico'
        WHEN AVG(NVL(p.valor_arriendo,0) / NULLIF(p.superficie,0)) <= 10000 THEN 'Medio'
        ELSE 'Alto'
    END                                              AS "CLASIFICACION"

FROM propiedad p
GROUP BY p.id_tipo_propiedad
HAVING AVG(NVL(p.valor_arriendo,0) / NULLIF(p.superficie,0)) > 1000
ORDER BY AVG(NVL(p.valor_arriendo,0) / NULLIF(p.superficie,0)) DESC;