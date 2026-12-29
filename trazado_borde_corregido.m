function perimetro = trazado_borde_corregido(imagen_borde, longitud_paso, tolerancia)
% TRAZADO_BORDE_CORREGIDO Calcula el perímetro de un borde binario usando el método del compás.
%   PERIMETRO = TRAZADO_BORDE_CORREGIDO(IMAGEN_BORDE, LONGITUD_PASO, TOLERANCIA)
%   traza el borde de IMAGEN_BORDE con pasos de LONGITUD_PASO y una TOLERANCIA
%   fraccional.

puntos_boundaries = bwboundaries(imagen_borde);
if isempty(puntos_boundaries)
    perimetro = 0;
    warning('No se encontraron bordes en la imagen.');
    return;
end
puntos = puntos_boundaries{1}; % Asumimos que es el primer o único borde de interés

punto_inicial = [puntos(1, 1), puntos(1, 2)];
numero_puntos_borde = size(puntos, 1);

if numero_puntos_borde < 2 % Necesitamos al menos dos puntos para formar un borde
    perimetro = 0;
    warning('El borde tiene menos de 2 puntos.');
    return;
end

pasos = 0; % Inicializar el contador de segmentos (pasos de la regla) a 0
punto_anterior = punto_inicial;
idx_actual_en_puntos = 1; % Índice para recorrer la lista de puntos del borde
ciclos_escaneo_borde = 0; % Contador para evitar bucles infinitos si no se cierra
continuar_busqueda = true;

% El primer punto del polígono aproximado es el punto_inicial.
% La búsqueda del siguiente punto del polígono comienza desde punto_anterior.

while continuar_busqueda
    punto_actual_candidato = [puntos(idx_actual_en_puntos, 1), puntos(idx_actual_en_puntos, 2)];
    
    % Calcular distancia euclidiana desde el último punto aceptado del polígono
    % al punto candidato actual del borde original.
    distancia = sqrt(sum((punto_anterior - punto_actual_candidato).^2));
    
    % Verificar si la distancia está dentro del rango deseado (longitud_paso +/- tolerancia)
    if (distancia <= longitud_paso * (1 + tolerancia)) && (distancia >= longitud_paso * (1 - tolerancia))
        pasos = pasos + 1; % Se ha completado un segmento del polígono
        punto_anterior = punto_actual_candidato; % El punto actual se convierte en el inicio del siguiente segmento
        
        % Comprobar si hemos regresado cerca del punto inicial para cerrar el polígono
        distancia_al_inicio = sqrt(sum((punto_inicial - punto_anterior).^2));
        
        % Condición para cerrar el bucle:
        % 1. El punto actual (que es el final del último segmento) está cerca del punto inicial.
        % 2. Se han dado al menos 3 pasos (para formar un polígono mínimo de 3 lados).
        if (distancia_al_inicio <= longitud_paso * (1 + tolerancia)) && (pasos > 2) % Ajustada la tolerancia aquí para ser simétrica
            continuar_busqueda = false;
        end
    end
    
    % Avanzar al siguiente punto del borde original
    idx_actual_en_puntos = idx_actual_en_puntos + 1;
    
    % Si hemos recorrido todos los puntos del borde original, reiniciamos el índice
    % y contamos un ciclo de escaneo.
    if idx_actual_en_puntos > numero_puntos_borde
        idx_actual_en_puntos = 1;
        ciclos_escaneo_borde = ciclos_escaneo_borde + 1;
    end
    
    % Condición de seguridad para evitar un bucle infinito
    % Si hemos escaneado la lista de puntos del borde demasiadas veces sin cerrar el polígono.
    if ciclos_escaneo_borde > 5 % Este valor puede necesitar ajuste
        warning('Se alcanzó el límite de ciclos de escaneo sin cerrar el perímetro. El resultado puede ser incorrecto.');
        continuar_busqueda = false; % Salir del bucle
    end
    
    % Si solo queda un punto por revisar y es el inicial, y no hemos podido cerrar antes (pocas iteraciones)
    % esto es una forma de asegurar que el bucle no se quede atascado si el último segmento no cierra perfectamente.
    % Esta condición puede ser más compleja dependiendo de la robustez que necesites.
    if idx_actual_en_puntos == 1 && ciclos_escaneo_borde > 0 && pasos == 0
        % Si dio una vuelta completa y no pudo dar ni un paso, es probable que longitud_paso sea inadecuada.
         warning('No se pudo dar ni un solo paso con la longitud_paso y tolerancia dadas después de un ciclo. El resultado puede ser incorrecto.');
         continuar_busqueda = false;
    end

end

perimetro = longitud_paso * pasos; % Perímetro es la longitud de cada paso por el número de pasos (segmentos)
end