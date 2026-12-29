% Proyecto final: Prototipo
% Diagnostico automatico de glaucoma
% Imagenes Medicas
%
% Luciano Alzate Llorente
% lucianoalzatel@javeriana.edu.co
%
% Lina Fernanda Perez Gartner
% linaf-perezg@javeriana.edu.co
%
% Creado: 01-06-2025
% Modificado: 02-06-2025


archivo_originales = dir("imagenes_originales/");
carpetas_procesamiento = ["imagenes_preprocesamiento", "imagenes_segmentacion", "imagenes_bordes", "imagenes_elipses", "imagenes_fractal", "reporte"];

% Creacion de carpetas en caso de que no existan
crear_carpetas(carpetas_procesamiento);

% Creacion de reporte de procesamiento
nombre_reporte = crear_reporte(carpetas_procesamiento(6) + "/" );

tiempo_total = 0;

for i = 1:length(archivo_originales)
    
    if archivo_originales(i).isdir == 1
        continue
    end
    
    tic;

    %nombre_imagen = archivo_originales(i).name;
    nombre_imagen = 'OS1_2.jpg';

    reporte = nombre_imagen + "; ";

    fprintf("Leyendo archivo %s...\n", nombre_imagen);

    imagen_original = imread("imagenes_originales/" +  nombre_imagen);

    % Preprocesamiento
    
    fprintf("Preprocesando %s para copa óptica...\n", nombre_imagen(1:5));
    preprocesada_copa_optica = preprocesamiento_copa_optica(imagen_original); % LISTO
    fprintf("Preprocesando %s para disco óptico...\n", nombre_imagen(1:5));
    preprocesada_disco_optico = preprocesamiento_disco_optico(imagen_original); % LISTO

    imwrite(lab2rgb(preprocesada_copa_optica), "imagenes_preprocesamiento/" + nombre_imagen(1:5) + "_preprocesada_copa_optica.jpg"); % LISTO
    imwrite(hsv2rgb(preprocesada_disco_optico), "imagenes_preprocesamiento/" + nombre_imagen(1:5) + "_preprocesada_disco_optico.jpg"); % LISTO

    % Segmentacion
    
    fprintf("Segmentando %s para disco óptico...\n", nombre_imagen(1:5));
    segmentada_disco_optico = segmentacion_disco_optico(preprocesada_disco_optico); % LISTO
    fprintf("Segmentando %s para copa óptica...\n", nombre_imagen(1:5));
    segmentada_copa_optica = segmentacion_copa_optica(preprocesada_copa_optica, segmentada_disco_optico);
    
    imwrite(segmentada_copa_optica, "imagenes_segmentacion/" + nombre_imagen(1:5) + "_segmentada_copa_optica.png");
    segmentada = imagen_original;
    segmentada(~segmentada_copa_optica) = 0;
    imwrite(segmentada, "imagenes_segmentacion/" + nombre_imagen(1:5) + "_segmentada_copa_optica_masc2.jpg");
    
    imwrite(segmentada_disco_optico, "imagenes_segmentacion/" + nombre_imagen(1:5) + "_mask_disco_optico.png"); % LISTO
    segmentada = imagen_original; % LISTO
    segmentada(~segmentada_disco_optico) = 0; % LISTO
    imwrite(segmentada, "imagenes_segmentacion/" + nombre_imagen(1:5) + "_segmentada_disco_optica_masc1.jpg"); % LISTO
    
    % Deteccion de bordes
    
    fprintf("Detecctando bordes %s para copa óptica...\n", nombre_imagen(1:5));
    borde_copa_optica = deteccion_bordes(segmentada_copa_optica);
    fprintf("Detecctando bordes %s para disco óptico...\n", nombre_imagen(1:5));
    borde_disco_optico = deteccion_bordes(segmentada_disco_optico);
    
    imwrite(borde_copa_optica, "imagenes_bordes/" + nombre_imagen(1:5) + "_borde_copa_optica.png");
    imwrite(borde_disco_optico, "imagenes_bordes/" + nombre_imagen(1:5) + "_borde_disco_optico.png");
    
    % Elipses de mejor ajuste
    
    fprintf("Hallando elipse de mejor ajuste %s para copa óptica...\n", nombre_imagen(1:5));
    [elipse_copa, elipse_borde_copa, a_copa, b_copa] = elipse_mejor_ajuste(borde_copa_optica);
    fprintf("Hallando elipse de mejor ajuste %s para disco óptico...\n", nombre_imagen(1:5));
    [elipse_disco, elipse_borde_disco, a_disco, b_disco] = elipse_mejor_ajuste(borde_disco_optico);

    imwrite(elipse_copa, "imagenes_elipses/" + nombre_imagen(1:5) + "_elise_copa_optica.png");
    imwrite(elipse_borde_copa, "imagenes_elipses/" + nombre_imagen(1:5) + "_elise_borde_copa_optica.png");

    imwrite(elipse_disco, "imagenes_elipses/" + nombre_imagen(1:5) + "_elise_disco_optica.png");
    imwrite(elipse_borde_disco, "imagenes_elipses/" + nombre_imagen(1:5) + "_elise_borde_disco_optica.png");
    
    % Razon Copa–Disco
    
    fprintf("Calculando razón copa–disco %s...\n", nombre_imagen(1:5));

    %area_copa = pi * a_copa * b_copa;
    %area_disco = pi * a_disco * b_disco;

    %RCD = area_copa/area_disco;

    RCD = round(max([a_copa, b_copa])/max([a_disco, b_disco]) * 100)/100;

    reporte = reporte + num2str(RCD) + "; ";

    if (RCD <= 0.45)
        % Diagnostico con RCD < 0.45
        diagnostico = 0;
        dimension_fractal = 0;

    elseif (RCD > 0.50)
        % Diagnostico con RCD > 0.5
        diagnostico = 1;
        dimension_fractal = 0;

    else
        % Diagnostico con dimension fractal

        % Trazado de borde
        
        longitudes = [exp(2), exp(2.4), exp(2.8), exp(3.2), exp(3.6), exp(4)];
        perimetros = zeros(1, length(longitudes));
        
        for i = 1:length(longitudes)
            perimetros(i) = trazado_borde_corregido(borde_copa_optica, longitudes(i), 0.1);
        end

        f = figure('visible', 'off');
            
        plot(log(longitudes), log(perimetros));
        hold on;

        recta = polyfit(log(longitudes), log(perimetros), 1);

        x_recta = linspace(min(log(longitudes)), max(log(longitudes)), 100); % 100 points for a smooth line

        % 4. Calculate corresponding y-values using the fitted coefficients
        y_recta = polyval(recta, x_recta); % polyval evaluates the polynomial at each x_fit point

        % 5. Plot the fitted line
        plot(x_recta, y_recta, 'r-', 'LineWidth', 2); % 'r-' makes it a red solid line
        
        title("Gráfico Richarson para " + nombre_imagen(1:3) + "–" + nombre_imagen(5))
        xlabel("ln($\epsilon$)", 'Interpreter', 'latex');
        ylabel("ln(L)", 'Interpreter', 'latex');

        hold off;

        % Add title and labels
        title("Gráfico Richarson para " + nombre_imagen(1:3) + "–" + nombre_imagen(5));
        xlabel("ln($\epsilon$)", 'Interpreter', 'latex');
        ylabel("ln(L)", 'Interpreter', 'latex');
        grid on; % It's good practice to add a grid for readability

        hold off;
    
        % Option 2: Save as an image file (e.g., PNG, PDF)
        print(f, carpetas_procesamiento(5) + "/" + nombre_imagen(1:5) + "_richardson.png", '-dpng', '-r300');
        close(f);

        % Dimension fractal y diagnóstico
        dimension_fractal = 1 - recta(1);
    
        if dimension_fractal < 1.04
            diagnostico = 1;
        else
            diagnostico = 0;
        end
        
    end
    
    tiempo = toc;
    tiempo_total = tiempo_total + tiempo;
    reporte = reporte + num2str(dimension_fractal) + "; " + num2str(diagnostico) + "; " + num2str(tiempo);
    
    % Realizar reporte .txt
    agregar_a_reporte(carpetas_procesamiento(6) + "/" + nombre_reporte, reporte);

    fprintf("Realizando reporte para %s...\n", nombre_imagen(1:5));
    
    disp("––––––––––––––––––––––––––––––––––––––––––––––––––––––––––");

    break

end

fprintf("Tiempo total: %s s.", num2str(tiempo_total));