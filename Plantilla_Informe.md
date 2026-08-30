# Informe de Laboratorio: Estructura de Computadores

**Nombre del Estudiante:** [Fabio Miguel Pérez Caamaño]  
**Fecha:** [31/08/2026]  
**Asignatura:** Estructura de Computadores
 
**Enlace del repositorio en GitHub:** https://github.com/efempic/fabio-perez-estructura-computadores-act01
 

---

## 1. Análisis del Código Base

### 1.1. Evidencia de Ejecución
Adjunte aquí las capturas de pantalla de la ejecución del `programa_base.asm` utilizando las siguientes herramientas de MARS:
*   **MIPS X-Ray** (Ventana con el Datapath animado).
*   **Instruction Counter** (Contador de instrucciones totales).
*   **Instruction Statistics** (Desglose por tipo de instrucción).

> [Inserte aquí las capturas de pantalla]
![MIPS X-Ray](img/xray_base.png)
![Instruction Counter](img/instruction_counter_base.png)
![Instruction Statistics](img/instruction_stats_base.png)

### 1.2. Identificación de Riesgos (Hazards)
Completa la siguiente tabla identificando las instrucciones que causan paradas en el pipeline:

| Instrucción Causante | Instrucción Afectada | Tipo de Riesgo (Load-Use, etc.) | Ciclos de Parada |
|----------------------|----------------------|---------------------------------|:----------------:|
| `lw $t6, 0($t5)`     | `mul $t7, $t6, $t0`  | Load-Use (Riesgo de Datos RAW)  |        1         |

### Explicación de la Identificación de Riesgos

1. **Identificación de la Dependencia:**
   * La instrucción `lw $t6, 0($t5)` carga en el registro temporal `$t6` el valor del elemento actual del vector (`vector_x[i]`) desde la memoria de datos.
   * La instrucción consecutiva `mul $t7, $t6, $t0` requiere de forma inmediata el valor de `$t6` como uno de sus operandos fuente para multiplicarlo por la constante `A`.

2. **Mecanismo del Conflicto (Riesgo Load-Use):**
   * En el cauce clásico de 5 etapas de MIPS (**IF, ID, EX, MEM, WB**), el dato solicitado por una instrucción de carga (`lw`) solo está disponible físicamente al finalizar la cuarta etapa (**MEM**).
   * La instrucción `mul` requiere dicho dato al ingresar a su tercera etapa (**EX**), momento en el cual `lw` apenas está iniciando su etapa MEM en el ciclo continuo.
   * A pesar de contar con circuitos de adelantamiento (*forwarding*), no es físicamente posible enviar un dato hacia atrás en el tiempo. Por lo tanto, la unidad de detección de riesgos de la CPU debe forzar **1 ciclo de parada (*stall*)** mediante la inserción de una burbuja (bloqueando el avance de `mul` y manteniendo el Program Counter fijo un ciclo).

3. **Otras Dependencias en el Código (Sin Parada gracias a Forwarding):**
   * Entre `mul $t7, $t6, $t0` y `addu $t8, $t7, $t1` existe una dependencia RAW sobre el registro `$t7`. Sin embargo, como `mul` calcula `$t7` en la etapa **EX**, el valor puede enviarse directamente mediante la red de adelantamiento (*ALU-to-ALU Forwarding*) a la entrada de la etapa EX de `addu` sin requerir ciclos de parada.
   * Lo mismo ocurre entre `addu $t8, $t7, $t1` y `sw $t8, 0($t9)` respecto a `$t8`, donde el dato se adelanta a la etapa MEM para el almacenamiento sin introducir paradas.

### 1.3. Estadísticas y Análisis Teórico
Dado que MARS es un simulador funcional, el número de instrucciones ejecutadas será igual en ambas versiones. Sin embargo, en un procesador real, el tiempo de ejecución (ciclos) varía. Completa la siguiente tabla de análisis teórico:

| Métrica | Código Base | Código Optimizado |
|---------|:-----------:|:-----------------:|
| Instrucciones Totales (según MARS) | 94 | 94 |
| Stalls (Paradas) por iteración | 1 | 0 |
| Total de Stalls (8 iteraciones) | 8 | 0 |
| **Ciclos Totales Estimados** (Inst + Stalls) | **102** | **94** |
| **CPI Estimado** (Ciclos / Inst) | **1.09** | **1.00** |

### Explicación del Análisis Teórico

1. **Instrucciones Totales en MARS (94 instrucciones):**
   * MARS es un simulador a nivel funcional que ejecuta secuencialmente cada instrucción. En el conteo se registran 94 instrucciones reales debido a que el ensamblador traduce las pseudoinstrucciones (como `la` o `lw` con etiquetas de memoria) en pares de instrucciones máquina (`lui` y `ori`/`lw`).
   * Dado que la optimización consiste únicamente en reordenar instrucciones existentes sin agregar ni eliminar operaciones, el conteo total de instrucciones ejecutadas permanece constante (94) en ambas versiones.

2. **Cálculo de Stalls (Paradas de Pipeline):**
   * **Código Base:** Presenta 1 conflicto *Load-Use* por iteración entre `lw` y `mul`, lo que introduce 1 ciclo de parada forzado por el procesador. Al procesar un arreglo de 8 elementos (`tamano = 8`), se generan:
     $$\text{Total de Stalls} = 1\text{ stall/iteración} \times 8\text{ iteraciones} = 8\text{ stalls}$$
   * **Código Optimizado:** La reordenación elimina la dependencia consecutiva entre la carga en memoria y su uso, alcanzando 0 stalls en todas las iteraciones.

3. **Ciclos Totales Estimados:**
   * En una arquitectura segmentada escalar ideal de 5 etapas, se completa 1 instrucción por ciclo de reloj una vez lleno el cauce. Los ciclos totales se calculan sumando las instrucciones base más las paradas introducidas por riesgos:
     $$\text{Ciclos Totales (Código Base)} = 94\text{ instrucciones} + 8\text{ stalls} = 102\text{ ciclos}$$
     $$\text{Ciclos Totales (Código Optimizado)} = 94\text{ instrucciones} + 0\text{ stalls} = 94\text{ ciclos}$$

4. **CPI Estimado (Ciclos por Instrucción):**
   * El CPI mide la eficiencia del pipeline dividiendo los ciclos totales entre el número de instrucciones ejecutadas:
     * **Código Base:** $\text{CPI} = \frac{102\text{ ciclos}}{94\text{ instrucciones}} \approx 1.085 \approx 1.09$
     * **Código Optimizado:** $\text{CPI} = \frac{94\text{ ciclos}}{94\text{ instrucciones}} = 1.00$
   * La versión optimizada logra el CPI ideal unitario (1.00), aprovechando al máximo el rendimiento del procesador sin tiempos muertos de CPU.

---

## 2. Optimización Propuesta

### 2.1. Evidencia de Ejecución (Código Optimizado)
Adjunte aquí las capturas de pantalla de la ejecución del `programa_optimizado.asm` utilizando las mismas herramientas que en el punto 1.1:
*   **MIPS X-Ray**.
*   **Instruction Counter**.
*   **Instruction Statistics**.

> [Inserte aquí las capturas de pantalla]
![MIPS X-Ray](img/xray_optimizado.png)
![Instruction Counter](img/instruction_counter_optimizado.png)
![Instruction Statistics](img/instruction_stats_optimizado.png)

### 2.2. Código Optimizado
Pega aquí el fragmento de tu bucle `loop` reordenado:

```asm
# Pega tu código aquí
# --- Bucle Optimizado (Sin paradas Load-Use) ---
loop:
    # --- Condición de salida ---
    beq $t3, $t2, fin     # Compara el índice actual $t3 con el límite $t2; si son iguales, salta a la etiqueta 'fin'
    
    # --- Cálculo de dirección de memoria de X ---
    sll $t4, $t3, 2       # Multiplica el índice i por 4 mediante desplazamiento lógico a la izquierda para obtener el offset en bytes
    addu $t5, $s0, $t4    # Suma la dirección base de vector_x ($s0) y el offset ($t4) para obtener la dirección efectiva de X[i]
    
    # --- Carga de dato ---
    lw $t6, 0($t5)        # Lee el valor del elemento X[i] desde la dirección apuntada por $t5 y lo almacena en $t6
    
    # --- Instrucción reordenada (Relleno del hueco de Load-Use) ---
    addu $t9, $s1, $t4    # Suma la dirección base de vector_y ($s1) y el offset ($t4) para calcular la dirección de destino Y[i]
    
    # --- Operaciones aritméticas (t6 ya está disponible sin stalls) ---
    mul $t7, $t6, $t0     # Multiplica el valor cargado X[i] ($t6) por la constante A ($t0) y guarda el producto en $t7
    addu $t8, $t7, $t1    # Suma el producto obtenido en $t7 con la constante B ($t1) y guarda el resultado final en $t8
    
    # --- Almacenamiento de resultado ---
    sw $t8, 0($t9)        # Escribe el resultado calculado ($t8) en la memoria en la dirección correspondiente a Y[i] ($t9)
    
    # --- Incremento y salto ---
    addi $t3, $t3, 1      # Incrementa el índice del bucle i en 1 unidad ($t3 = $t3 + 1)
    j loop                # Salta incondicionalmente al inicio de la etiqueta 'loop' para la siguiente iteración
```

### 2.3. Justificación Técnica de la Mejora
Explica qué instrucción moviste y por qué colocarla entre el `lw` y el `mul` elimina el riesgo de datos:

> **Instrucción reubicada:**
> Se movió la instrucción `addu $t9, $s1, $t4` (responsable de calcular la dirección de memoria efectiva para el elemento de destino `vector_y[i]`) desde la parte final del cuerpo del bucle para posicionarla exactamente entre `lw $t6, 0($t5)` y `mul $t7, $t6, $t0`.

### Explicación Técnica Detallada

1. **Resolución de la Latencia de Memoria (*Load Latency*):**
   * En el cauce clásico MIPS de 5 etapas (**IF $\rightarrow$ ID $\rightarrow$ EX $\rightarrow$ MEM $\rightarrow$ WB**), la lectura física de un dato en la memoria RAM ocurre en la cuarta etapa (**MEM**).
   * Cuando la instrucción siguiente es un cálculo aritmético como `mul`, este requiere tener listos los operandos al ingresar a su tercera etapa (**EX**).
   * En el código base, al estar `mul` inmediatamente después de `lw`, el hardware se ve obligado a congelar el procesador (insertando 1 ciclo de parada o *stall*) porque el valor de `$t6` aún no ha terminado de ser leído de la etapa MEM.

2. **Independencia Funcional de la Instrucción Intercalada:**
   * La instrucción `addu $t9, $s1, $t4` realiza la suma de la dirección base de `vector_y` (`$s1`) y el desplazamiento en bytes (`$t4`).
   * Como esta operación no lee ni modifica el registro `$t6`, es totalmente independiente del resultado de `lw`, garantizando que no se introduzca ninguna dependencia de datos adicional ni se altere el resultado lógico del algoritmo.

3. **Alineación Temporal con la Red de Adelantamiento (*Forwarding*):**
   * Al colocar `addu $t9, $s1, $t4` como instrucción intermedia, el cauce ejecuta trabajo computacional útil durante el ciclo que antes se perdía en inactividad.
   * **Ciclo $N$:** `lw` entra a la etapa **MEM** (accede a memoria y obtiene `$t6`) mientras `addu` entra a la etapa **EX** (calcula `$t9`).
   * **Ciclo $N+1$:** `mul` entra a la etapa **EX**. En este preciso instante, el dato de `$t6` ya está disponible a la salida del registro interetapa **MEM/WB**, permitiendo que la unidad de adelantamiento (*forwarding unit*) lo inyecte directamente a la entrada de la ALU.
   * Gracias a esta separación temporal de un ciclo, el procesador ejecuta la multiplicación sin esperar ningún ciclo de parada (*0 stalls*).
---

## 3. Comparativa de Resultados

| Métrica | Código Base | Código Optimizado | Mejora (%) |
|---------|:-----------:|:-----------------:|:----------:|
| **Ciclos Totales** | 102 | 94 | **7.84%** |
| **Stalls (Paradas)** | 8 | 0 | **100.00%** |
| **CPI** | 1.09 | 1.00 | **8.26%** |

### Explicación de la Comparativa de Resultados

1. **Cálculo de Ciclos Totales:**
   * En una arquitectura segmentada ideal (CPI = 1.0), el procesador requeriría tantos ciclos de reloj como instrucciones ejecutadas (94 según MARS).
   * **Código Base:** Debido al riesgo de datos *Load-Use* entre `lw` y `mul`, el hardware introduce 1 ciclo de parada (*stall*) por cada elemento procesado. Al realizarse 8 iteraciones, se generan 8 stalls totales:
     $$\text{Ciclos Totales (Base)} = 94\text{ instrucciones} + 8\text{ stalls} = 102\text{ ciclos}$$
   * **Código Optimizado:** Al reordenar el código e intercalar la instrucción independiente `addu $t9, $s1, $t4`, se suprimen todas las burbujas en el cauce (0 stalls):
     $$\text{Ciclos Totales (Optimizado)} = 94\text{ instrucciones} + 0\text{ stalls} = 94\text{ ciclos}$$
   * **Porcentaje de Mejora en Ciclos:**
     $$\text{Mejora (\%)} = \left(\frac{102 - 94}{102}\right) \times 100\% = 7.84\%$$

2. **Eliminación de Stalls (Paradas):**
   * Se redujeron los ciclos de inactividad de **8 a 0**, alcanzando una reducción y optimización del **100.00%** de los tiempos muertos causados por dependencias de memoria en el bucle.

3. **Comportamiento del CPI (Ciclos por Instrucción):**
   * **Código Base:** $\text{CPI} = \frac{102\text{ ciclos}}{94\text{ instrucciones}} \approx 1.085 \approx 1.09$
   * **Código Optimizado:** $\text{CPI} = \frac{94\text{ ciclos}}{94\text{ instrucciones}} = 1.00$
   * **Porcentaje de Mejora en CPI:**
     $$\text{Mejora (\%)} = \left(\frac{1.085 - 1.000}{1.085}\right) \times 100\% \approx 8.26\%$$
   * El código optimizado alcanza el CPI ideal de 1.00 característico de una arquitectura RISC segmentada de una sola emisión (*single-issue*) sin penalizaciones de pipeline.

---

## 4. Conclusiones
¿Qué impacto tiene la segmentación en el diseño de software de bajo nivel? ¿Es siempre posible eliminar todas las paradas?

### Impacto de la Segmentación en el Software de Bajo Nivel y Reflexión Profesional

1. **Comprensión de la Microarquitectura en la Ingeniería Informática:**
   * La realización de este laboratorio representó un reto técnico significativo, especialmente al comprender que el rendimiento del software no depende únicamente de la complejidad algorítmica en alto nivel, sino de la forma en que las instrucciones interactúan directamente con la microarquitectura del procesador.
   * Para un futuro ingeniero informático, esta actividad resulta sumamente enriquecedora, ya que permite comprender los mecanismos internos que aplican los compiladores modernos (como la optimización de código, reordenación de instrucciones y planificación de registros). Este conocimiento es fundamental para áreas clave como el desarrollo de sistemas embebidos, computación de alto rendimiento, optimización de motores de ejecución y desarrollo de software crítico en tiempo real.

2. **Resolución del Reto Mediante el Análisis Teórico y la Experimentación:**
   * Aunque el simulador MARS es una excelente herramienta para verificar la corrección funcional del programa, por su naturaleza de simulación funcional secuencial no refleja en sus contadores de ejecución las paradas de reloj (*stalls*) ni el comportamiento temporal del *pipeline*.
   * Por esta razón, el descubrimiento y diagnóstico de la problemática (*riesgo Load-Use*) fue un ejercicio puramente teórico y analítico. Mediante la lectura detallada del material académico proporcionado por el docente, la consulta de la guía de instrucciones MIPS y la experimentación paso a paso con el código base, fue posible identificar la ventana de latencia entre el acceso a memoria y la unidad aritmética, deduciendo matemáticamente la penalización de ciclos y planteando la reordenación óptima.

3. **¿Es siempre posible eliminar todas las paradas en un procesador segmentado?**
   * **No siempre es factible suprimir la totalidad de los *stalls*:**
     * **Limitaciones por dependencias estrictas:** En algoritmos con cadenas densas de dependencias de datos consecutivas (donde cada instrucción requiere estrictamente el resultado de la inmediatamente anterior), no existen instrucciones independientes disponibles para intercalar, haciendo inevitable la inserción de burbujas en el cauce.
     * **Riesgos de control (Bifurcaciones):** Los saltos condicionales y bucles introducen incertidumbre sobre cuál será la siguiente instrucción a buscar. Si el procesador no cuenta con mecanismos avanzados de predicción de saltos (*Branch Prediction*) o ranuras de retardo de salto (*Branch Delay Slots*), se generan penalizaciones inevitables al vaciar el cauce.
     * **Limitaciones de recursos (Riesgos Estructurales):** En hardware con accesos compartidos a buses o memorias unificadas, dos etapas pueden competir por el mismo recurso físico.
   * En tales escenarios, el desarrollador o compilador debe recurrir a técnicas más avanzadas como el desenrollado de bucles (*Loop Unrolling*), vectorización de operaciones o apoyarse en microarquitecturas con ejecución fuera de orden (*Out-of-Order Execution*) y renombre de registros.
