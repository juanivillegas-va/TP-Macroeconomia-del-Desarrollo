# TP Macroeconomía del Desarrollo: persistencia del talento y crédito

Extensión de Buera, Kaboski y Shin (2011, AER), *Finance and Development: A Tale of Two Sectors*.

Sebastián Litvak, Tomás Baigorria y Juan Ignacio Villegas.

## Qué queremos hacer

1. **Persistencia.** Mover la persistencia del talento (γ) en BKS y ver a partir de qué persistencia la misallocation desaparece o es muy baja en cada sector. Calibración de EE.UU.
2. **Dinámica.** Agregarle a BKS la transición entre estados estacionarios, sector por sector, como en Moll (2014). Calibración de EE.UU.
3. **Argentina.** Calibrar BKS con datos de Argentina y ver dónde queda su ϕ.

## Cómo está organizado

```
matlab/
├── modelo_base/             el modelo de BKS (funciones)
├── persistencia/            punto 1: grilla de persistencias, tabla y gráfico
├── transicion/              punto 2: transición entre estados estacionarios
├── correr_modelo_base.m     paso 1: corre el modelo base
├── correr_persistencia.m    paso 2: mueve la persistencia (punto 1)
└── correr_transicion.m      paso 3: transición después de un shock al crédito (punto 2)
```

El código corre en MATLAB y en Octave, sin toolboxes. Todo se corre desde la carpeta `matlab/`: en MATLAB, `cd('...\TP-Macroeconomia-del-Desarrollo\matlab')` y después el nombre del script (o abrirlo y apretar Run).

Los resultados van a `resultados/` y `resultados_prueba/`, que no se suben al repositorio (están en `.gitignore`): cada uno los genera corriendo el código.

**Mientras corre, MATLAB queda "No responde".** Es normal: está calculando con un núcleo al 100% (en el Administrador de tareas se ve como ~8% de CPU en una compu de 12 núcleos). Lo que imprime aparece cuando termina cada paso. Si hace falta usar MATLAB en paralelo, se puede abrir una segunda ventana.

## Paso 1: el modelo base

`correr_modelo_base.m` resuelve el estado estacionario de BKS calibrado a EE.UU., con la persistencia calibrada (γ = 0,895), en dos casos: crédito perfecto (ϕ = 1) y crédito malo (ϕ = 0,10). Después compara precios, producto y PTF por sector.

```matlab
correr_modelo_base
```

Con la grilla completa cada equilibrio tarda unos minutos. Para probar que todo anda, poné `rapido = true` al principio del script: usa grillas chicas y los números cambian un poco.

Resultado con la grilla completa:

| | ϕ = 1 | ϕ = 0,10 | Cambio |
|---|---|---|---|
| Tasa de interés | 0,040 | −0,043 | |
| PIB | 3,38 | 1,72 | −49% |
| PTF agregada | 1,56 | 1,10 | −29% |
| PTF servicios | 1,37 | 1,11 | −19% |
| PTF industria | 1,55 | 0,70 | −55% |
| Empleados por establecimiento, industria | 46,7 | 77,9 | |
| Financiamiento externo / PIB | 2,24 | 0,34 | |

BKS, con ϕ = 0, obtienen −36% de PTF agregada, −26% en servicios y −55% en industria. Usamos ϕ = 0,10 porque con ϕ = 0 el equilibrio queda en una esquina que el código no logra encontrar: los empleados ahorran pero nadie les puede pedir prestado, y la tasa de interés cae hasta −δ (hasta que dejan de ahorrar). No es que el equilibrio no exista, sino que numéricamente es muy inestable.

### Funciones del modelo base

| Archivo | Qué hace |
|---|---|
| `parametros.m` | Parámetros calibrados a EE.UU. y tamaño de las grillas. |
| `completar_parametros.m` | α y θ a partir de α + θ y la participación del capital. |
| `grillas.m`, `grilla_talento.m` | Grilla de talento (Pareto truncada) y de riqueza. |
| `empresario.m` | Problema estático del empresario con la restricción de crédito de BKS (Proposición 1). |
| `ocupacion.m` | Elección entre asalariado, empresario de servicios y empresario industrial. |
| `tablas.m` | Junta los dos anteriores para precios dados. |
| `hogares.m`, `mejora.m`, `aurea.m`, `howard.m`, `ubicar.m` | Problema de ahorro (ecuación de Bellman). |
| `distribucion.m` | Distribución estacionaria de riqueza y talento. |
| `evaluar.m`, `agregados.m`, `indice_precios.m` | Dados los precios: hogares, distribución, agregados y excesos de demanda. |
| `equilibrio.m` | Busca r, w y p_S que vacían los mercados de capital, trabajo y servicios. |
| `medidas.m` | PIB, PTF por sector, tamaños, financiamiento externo. |
| `lado_produccion.m`, `vaciar_produccion.m`, `calibracion.m` | Calibración con crédito perfecto (`[prm, o] = calibracion();` la reproduce). |

### Calibración

| Parámetro | BKS | Este trabajo | Dato que reproduce |
|---|---|---|---|
| η | 4,84 | 4,84 | (del paper) |
| α + θ | 0,79 | 0,79 | (del paper) |
| κ_M | 4,68 | 6,47 | 47 empleados por establecimiento en industria |
| ψ | 0,91 | 0,919 | 25% del PIB en industria |
| γ | 0,89 | 0,895 | 10% de cierre anual |
| β | 0,92 | 0,921 | tasa de interés de 4% |
| Corte de la Pareto | — | 7,0 | 14 empleados por establecimiento en servicios |

## Paso 2: mover la persistencia

`correr_persistencia.m` repite el ejercicio del paso 1 para cada persistencia de la grilla (γ entre 0,75 y 0,99), con todos los demás parámetros fijos en la calibración. Para cada γ resuelve el modelo con crédito perfecto y con crédito malo, y mide cuánta PTF pierde cada sector. Después busca el umbral: la persistencia mínima para que la pérdida de cada sector quede por debajo de un corte (5%, 10%, 15% y 20%).

```matlab
correr_persistencia
```

Guarda en `resultados/` la tabla (`punto1.csv`, `punto1.mat`) y el gráfico (`punto1.png`). Con la grilla completa son 18 equilibrios: lleva horas en Octave y menos en MATLAB. Con `rapido = true` corre con grillas chicas y tres persistencias.

Resultado con la grilla completa (pérdida de PTF con ϕ = 0,10 contra ϕ = 1):

| γ | Años que dura una idea | Servicios | Industria |
|---|---|---|---|
| 0,75 | 4 | 30,5% | 57,2% |
| 0,80 | 5 | 27,4% | 56,9% |
| 0,85 | 6,7 | 23,5% | 56,3% |
| 0,895 (calibrado) | 9,5 | 18,8% | 54,9% |
| 0,92 | 12,5 | 15,5% | 53,2% |
| 0,95 | 20 | 11,0% | 49,5% |
| 0,97 | 33 | 7,1% | 44,1% |
| 0,98 | 50 | 4,0% | 41,2% |
| 0,99 | 100 | 1,0% | 36,5% |

En servicios la pérdida baja del 10% cuando una idea dura unos 23 años (γ ≈ 0,956). En industria no baja del 10% ni con ideas que duran 100 años: el costo fijo exige tanta riqueza propia que el autofinanciamiento no alcanza.

## Paso 3: la transición (punto 2)

`correr_transicion.m` calcula qué pasa año por año después de un shock sorpresivo y permanente al crédito (ϕ cambia de golpe), con previsión perfecta, como en Buera y Shin (2013, apéndice B.2). Mide cuántos años tarda la PTF de cada sector en hacer la mitad del camino al nuevo estado estacionario, como Moll (2014).

```matlab
correr_transicion
```

### Cómo funciona

Para cada γ de la lista:

1. **Las dos fotos.** Resuelve el estado estacionario con el crédito de antes (`phi_ini`) y con el de después (`phi_fin`), con `equilibrio.m`. De la primera sale la distribución de riqueza y talento con la que arranca la economía; de la segunda, el valor al final del camino.
2. **La película.** `transicion.m` adivina un camino de precios (r, w, p_S) para cada año t = 0, …, T−1 y repite hasta que todos los mercados cierran todos los años:
   - **hacia atrás**, de T−1 a 0: con los precios de cada año, un paso de la ecuación de Bellman (`tablas.m` y `mejora.m`) usando el valor del año siguiente. Sale cuánto ahorra cada uno cada año;
   - **hacia adelante**, de 0 a T−1: arranca con la distribución de la foto inicial, calcula los excesos de demanda de capital, trabajo y servicios de cada año (`agregados.m`) y mueve a la gente un año (`paso_distribucion.m`);
   - **corrige los precios** de cada año según el exceso de demanda de ese año, usando cómo responden los mercados a los precios en el estado final (un jacobiano "de corto plazo"). La corrección está amortiguada y es adaptativa: si en algún año el exceso cambia de signo entre iteraciones (oscila), ese año se corrige más suave.
3. **Las medidas.** Con `medidas.m`, PTF por sector, PIB, capital y financiamiento externo de cada año, y las vidas medias con `vida_media.m`.

### Opciones (al principio de `correr_transicion.m`)

| Opción | Qué hace | Por defecto |
|---|---|---|
| `grilla` | `'chica'` (80 nodos de riqueza × 21 de talento), `'intermedia'` (150 × 27) o `'completa'` (250 × 35) | `'chica'` |
| `prueba_quieta` | `true`: ϕ no cambia y la economía arranca en su estado estacionario. Tiene que quedarse quieta: una sola iteración, con el error del estado estacionario. **Correrlo primero cada vez que se toque el código.** | `false` |
| `chequeo_horizonte` | `true`: repite el primer γ con T = 150 (arrancando del camino de T = 125) y pone las dos filas en la tabla. Si dan lo mismo, T = 125 alcanza. | `false` |
| `phi_ini`, `phi_fin` | crédito antes y después del shock | 1 y 0,10 |
| `gammas` | persistencias a correr | 0,895, 0,92 y 0,95 |
| `T` | años de la transición | 125 |
| `tol` | error máximo de los mercados en todos los años | 5e-4 |

Resultados: con grilla chica en `resultados_prueba/transicion_chica/`, con las otras en `resultados/transicion_<grilla>/`. Guarda la tabla (`punto2.csv`), los caminos completos (`punto2.mat`, en `res(i).S`) y dos gráficos (`punto2_caminos.png`: PTF de cada sector año por año; `punto2_vida_media.png`: vida media contra persistencia). **Guarda después de cada γ**: si la corrida se corta, lo terminado no se pierde.

### Cuánto tarda

Lo caro es el paso de Bellman, que crece con (nodos de riqueza)² × (nodos de talento)². Una transición converge en unas 25 a 30 iteraciones.

| Grilla | Por iteración (MATLAB) | Por γ | Uso |
|---|---|---|---|
| Chica | ~75 s | ~35 min | pruebas y presentación |
| Intermedia | ~7–8 min (estimado) | ~3,5 h | números del trabajo final |
| Completa | ~30 min (estimado) | ~14 h | inviable para varios γ |

Los estados estacionarios solos son rápidos con cualquier grilla (segundos con la chica, minutos con la completa).

### Funciones de la transición

| Archivo | Qué hace |
|---|---|
| `transicion/transicion.m` | El motor: dadas las dos fotos, calcula el camino de precios que cierra todos los mercados todos los años. |
| `modelo_base/paso_distribucion.m` | Un paso de la ley de movimiento de la distribución (la misma matriz que `distribucion.m`, aplicada una vez). |
| `transicion/vida_media.m` | Años hasta que una variable hace la mitad del camino entre dos valores (interpola entre años). |
| `transicion/resumen.m` | Calcula e imprime las vidas medias de una transición. |
| `transicion/guardar.m` | Imprime y guarda la tabla y los caminos. |
| `transicion/grafico_punto2.m` | Los dos gráficos. |

### Resultado con la grilla chica (preliminar)

Corte del crédito de ϕ = 1 a ϕ = 0,10. Años hasta la mitad del camino:

| γ | Años que dura una idea | PTF industria | Capital | PTF servicios, desde el impacto | PTF industria, desde el impacto | Error |
|---|---|---|---|---|---|---|
| 0,895 | 9,5 | 12,2 | 15,1 | 28,6 | 16,9 | 5e-4 |
| 0,92 | 12,5 | 16,2 | 18,6 | 24,8 | 22,1 | 1e-3 |
| 0,95 | 20 | 26,2 | 29,4 | 10,5 | 33,9 | 9e-4 |

(Las dos últimas filas se corrieron con la tolerancia vieja, 1e-3. Con γ = 0,895 bajar la tolerancia a 5e-4 no cambia ningún número.)

Qué sale:

- **Industria: el *trade-off* de Moll.** Con más persistencia pierde menos a largo plazo, pero tarda mucho más en llegar: 12, 16 y 26 años para la mitad del camino (la versión anterior del código daba 12, 17 y 26). En el año del shock cae poco (~10%); la pérdida viene de que la riqueza de los empresarios industriales se va desacumulando.
- **Servicios: cae de más.** En el año del shock la PTF cae 24–30%, por debajo de su nuevo nivel de largo plazo, y después se recupera. Motivo: el salario cae de golpe y mucha gente poco talentosa se vuelve empresaria en servicios (con γ = 0,895 los empresarios de servicios pasan de 5,8% a 7,6% de la población en el impacto y vuelven con los años). Por eso la medida de Moll (mitad del camino desde el estado inicial) da 0 años para servicios: ya en el año 0 pasó la mitad. La medida útil es **desde el impacto**: la mitad del camino entre el valor del año 0 y el final.
- **Capital:** 15 a 29 años, en el rango de Moll (15 a 25).

**Cuidado al usar estos números:**
- Son con la grilla chica. Hay quiebres en las curvas cerca del año 27 (γ = 0,895) y del 34 (γ = 0,92), en los dos sectores a la vez, que pueden ser de la grilla. Los números finales tienen que salir de la grilla intermedia.
- En servicios con γ = 0,95 la mitad del camino desde el impacto es rápida (10,5 años) pero el resto es muy lento: mejor mostrar el gráfico que solo el número.

## Lo que falta

### Punto 2 (Sebastián)

- [x] Programar la transición y probarla (se queda quieta; reproduce los números de la versión anterior).
- [x] Correr los tres γ con grilla chica.
- [ ] Correr con grilla intermedia (γ = 0,895 primero, después 0,92 y 0,95) y comparar con la chica.
- [ ] Chequeo de horizonte: T = 150 contra T = 125.
- [ ] Escribir la sección de dinámica y resultados en el Overleaf.

### Punto 3: Argentina (Tomás)

**3.1. El dato.** El financiamiento externo sobre PIB de Argentina con la definición de BKS (crédito privado + bonos privados + capitalización bursátil × 0,33, el cociente libro/mercado que usan ellos) es 0,28 en 1991–2000 según BKS. Chequear de dónde sale (Beck, Demirgüç-Kunt y Levine 2000, Financial Structure Database del Banco Mundial) y si conviene un período más reciente. Dejar anotada la fuente exacta para el Overleaf.

**3.2. El ϕ argentino.** Es el ϕ con el que el financiamiento externo sobre PIB del modelo (`medidas.m`, campo `ExtFin_GDP`) iguala al dato. Con ϕ = 0,10 el modelo da 0,34, así que el ϕ argentino está por debajo de 0,10, donde el equilibrio cuesta más (la tasa de interés se acerca a −δ). Conviene barrer ϕ hacia abajo, usando cada solución como punto de partida de la siguiente, e interpolar:

```matlab
addpath('modelo_base');
prm = parametros(); prm.Na = 80; prm.Nz = 21;     % grilla chica; sacar esta linea para la completa
gr = grillas(prm);
o = vaciar_produccion(prm, 0.04); pS_ref = o.pS;   % precios del benchmark para valuar el producto

phis = 0.10:-0.01:0.03;
EF = nan(size(phis)); R = nan(size(phis));
guess = [-0.043 0.643 0.726]; st = [];
for i = 1:numel(phis)
    p = prm; p.phi = phis(i);
    [A, st, info] = equilibrio(p, gr, guess, st);
    m = medidas(p, gr, A, pS_ref);
    EF(i) = m.ExtFin_GDP; R(i) = m.r;
    fprintf('phi %.2f -> ExtFin/PIB %.3f | r %.4f | error %.1e\n', phis(i), EF(i), m.r, info.max_err);
    guess = [A.r A.w A.pS];          % arrancar el proximo desde esta solucion
end
[EFs, ord] = sort(EF);
phi_arg = interp1(EFs, phis(ord), 0.28)
```

Probado con la grilla chica (barriendo 0,10, 0,08 y 0,06): converge sin problemas en los tres (error ≤ 7e-5) y da ExtFin/PIB de 0,337, 0,273 y 0,208, o sea **`phi_arg` ≈ 0,082 (preliminar)**. Las tasas de interés quedan entre −0,043 y −0,046.

Después confirmar resolviendo el equilibrio en `phi_arg` y chequeando que `ExtFin_GDP` dé 0,28 (si no, achicar el paso del barrido cerca de ese valor). Si algún ϕ no converge (`info.max_err` grande), probar otro punto de partida o sacar ese ϕ del barrido. Hacerlo primero con la grilla chica (unos 15 minutos) y después con la completa (unas horas).

**3.3. Cuánto pierde Argentina.** Con `phi_arg`, comparar con ϕ = 1 la PTF agregada y por sector, como la tabla del paso 1 (`correr_modelo_base.m` hace lo mismo con ϕ = 0,10: copiarlo cambiando ese valor).

**3.4. La transición argentina.** Con `correr_transicion.m`, cambiando arriba:

```matlab
phi_ini = phi_arg;      % el valor de 3.2
phi_fin = 1;            % mejora del credito (probar tambien un valor intermedio, por ejemplo 0.30)
gammas  = 0.8952427665804356;
```

Ojo: el script usa como punto de partida del equilibrio `[-0.043 0.643 0.726]` para cualquier ϕ < 1. Si `phi_fin` es intermedio y el equilibrio tarda o no converge, cambiar esa línea (`guess = ...`) por precios más cercanos. Con `phi_ini` bajo la transición puede necesitar más iteraciones que la del punto 2. Primero `prueba_quieta = true` con `phi_fin = phi_arg` para confirmar que se queda quieta.

**3.5. Robustez del punto 1.** Repetir `correr_persistencia.m` con el κ_M de BKS (4,68) en vez del nuestro (6,47), dejando todo lo demás fijo (en `parametros.m`, o en `punto1.m` después de `prm0 = parametros();`). Es un chequeo de sensibilidad, no una calibración nueva: con 4,68 la industria ya no tiene 47 empleados por establecimiento. La pregunta es si "la industria no baja del 10% de pérdida ni con γ = 0,99" depende de ese valor. Guardar en otra carpeta (opción `salida`) para no pisar los resultados.

**3.6. Overleaf.** Sección de Argentina (dato, ϕ, pérdidas, transición) y tabla y gráfico del punto 1. Correcciones pendientes: mencionar que la elección de ocupación tiene un shock logit chico (`xi` en `parametros.m`, 5% del salario) que BKS no tienen, y cambiar "con ϕ = 0 no hay equilibrio" por "numéricamente inestable".

Tiempos aproximados con grilla chica: 3.2 unos 15 minutos, 3.4 entre 30 y 60 minutos, 3.5 unos 30 minutos.

## Referencias

- Buera, F. J., Kaboski, J. P. y Shin, Y. (2011). Finance and Development: A Tale of Two Sectors. *American Economic Review*, 101(5), 1964–2002.
- Moll, B. (2014). Productivity Losses from Financial Frictions: Can Self-Financing Undo Capital Misallocation? *American Economic Review*, 104(10), 3186–3221.
- Buera, F. J. y Shin, Y. (2013). Financial Frictions and the Persistence of History: A Quantitative Exploration. *Journal of Political Economy*, 121(2), 221–272.
- Beck, T., Demirgüç-Kunt, A. y Levine, R. (2000). A New Database on the Structure and Development of the Financial Sector. *World Bank Economic Review*, 14(3), 597–605.
