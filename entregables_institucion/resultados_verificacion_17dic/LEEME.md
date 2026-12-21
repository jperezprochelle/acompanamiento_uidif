# Corrida de verificación con las bases reales (17 dic 2026)

Resultados agregados del código para la institución (`entregables_institucion/codigo/`) corrido con las bases reales de `datos/originales/`, para el diplomado con las dos reglas de atribución:

- `diplomado/unico/`: solo secciones con un docente.
- `diplomado/todos/`: secciones compartidas repartidas por igual entre sus docentes.
- `comun/`: auditorías de importación y panel.

Entorno: R 4.3.3, did 2.5.1, DRDID 1.4.1, BMisc 1.4.11, fixest 0.14.2, MatchIt 4.7.2 (Linux, en el computador de Gabriela).

Comparación con la corrida del ramo (`salidas/` de la carpeta principal, regla de un docente): los efectos (ATT), los conteos y los valores p de las pruebas de tendencias previas son idénticos. Los errores estándar del bootstrap difieren entre -10 % y +14 %, por la versión de los paquetes y la plataforma. Esto cambia una sola conclusión al 7 %: el DiD con cohortes y docentes comunes, corte 2026, nota (`11_cohortes_comunes_resultados.csv`), que pasa de p = 0,091 a p = 0,067. Esa especificación no aparece en el informe del ramo.

No contiene identificadores. Las bases intermedias de esta corrida quedaron fuera de OneDrive.
