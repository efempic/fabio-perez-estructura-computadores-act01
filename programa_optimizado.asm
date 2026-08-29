# Laboratorio: Estructura de Computadores
# Actividad: Optimización de Pipeline en Procesadores MIPS
# Objetivo: Calcular Y[i] = A * X[i] + B e identificar riesgos de datos.

.data
    vector_x: .word 1, 2, 3, 4, 5, 6, 7, 8   # Declaración del vector X con 8 elementos enteros
    vector_y: .space 32                     # Reserva de 32 bytes en memoria para el vector Y (8 palabras)
    const_a:  .word 3                       # Constante multiplicativa A inicializada en 3
    const_b:  .word 5                       # Constante aditiva B inicializada en 5
    tamano:   .word 8                       # Cantidad de elementos a procesar en los vectores

.text
.globl main

main:
    # --- Inicialización ---
    la $s0, vector_x      # Carga la dirección de memoria base del arreglo vector_x en el registro $s0
    la $s1, vector_y      # Carga la dirección de memoria base del arreglo vector_y en el registro $s1
    lw $t0, const_a       # Carga el valor de la constante A desde la memoria en el registro $t0
    lw $t1, const_b       # Carga el valor de la constante B desde la memoria en el registro $t1
    lw $t2, tamano        # Carga el límite de iteraciones (tamano = 8) desde la memoria en el registro $t2
    li $t3, 0             # Inicializa el contador del índice i en 0 en el registro temporal $t3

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

fin:
    # --- Finalización del programa ---
    li $v0, 10            # Carga el código del servicio 10 del sistema en $v0 para indicar la terminación del programa
    syscall               # Ejecuta la llamada al sistema para finalizar la ejecución de forma segura