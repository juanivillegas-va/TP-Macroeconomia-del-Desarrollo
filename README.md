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
├── argentina/               punto 3: ϕ de Argentina y cuánto pierde
├── correr_modelo_base.m     paso 1: corre el modelo base
├── correr_persistencia.m    paso 2: mueve la persistencia (punto 1)
├── correr_transicion.m      paso 3: transición después de un shock al crédito (punto 2)
└── correr_argentina.m       punto 3: calibra ϕ para Argentina (3.2) y lo compara con ϕ = 1 (3.3)
```

El código corre en MATLAB y en Octave, sin toolboxes. Todo se corre desde la carpeta `matlab/`: en MATLAB, `cd('...\TP-Macroeconomia-del-Desarrollo\matlab')` y después el nombre del script (o abrirlo y apretar Run).

Los resultados van a `resultados/` y `resultados_prueba/`, que no se suben al repositorio (están en `.gitignore`): cada uno los genera corriendo el código.

**Mientras corre, MATLAB queda "No responde".** Es normal: está calculando con un núcleo al 100% (en el Administrador de tareas se ve como ~8% de CPU en una compu de 12 núcleos). Lo que imprime aparece cuando termina cada paso. Si hace falta usar MATLAB en paralelo, se puede abrir una segunda ventana.

## Paso 1: el modelo base

`correr_modelo_base.m` resuelve el estado estacionario de BKS calibrado a EE.UU., con la persistencia calibrada (γ = 0,895), en dos casos: crédito perfecto (ϕ = 1) y crédito malo (ϕ = 0,10). Después compara precios, producto y PTF por sector.

```matlab
correr_modelo_base
```

Arriba del script se elige la grilla: `grilla = 'chica'` (por defecto: tarda segundos y los números cambian un poco) o `'completa'` (unos minutos por equilibrio; es la de la tabla de abajo). Los resultados van a `resultados_prueba/modelo_base_chica/` o a `resultados/modelo_base_completa/`.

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

BKS, con ϕ = 0, obtienen −36% de PTF agregada, −26% en servicios y −55% en industria. El mismo experimento, con ϕ casi cero, está en el paso 2 ("El experimento de BKS"): da −21% en servicios y −58% en industria.

**La tasa de interés con poco crédito.** Con crédito malo los empresarios casi no pueden endeudarse, entonces sobra ahorro y la tasa cae: −4,3% con ϕ = 0,10 y −6,1% con ϕ = 0,01. Alquilar capital cuesta r + δ, y con ϕ chico la tasa queda por debajo de −δ = −6%. Antes `equilibrio.m` no dejaba que r baje de −δ (y `empresario.m` suponía r + δ > 0), y por eso con ϕ cerca de 0 el equilibrio no se encontraba. Ahora el piso de r es una opción (`prm.rmin`) y `empresario.m` acepta r + δ ≤ 0: en ese caso cada empresario usa todo el capital que le permite la restricción. Con ϕ = 0 exacto nadie puede endeudarse, lo que ahorran los empleados no tiene a quién financiar y el mercado de capitales no cierra (la tasa llega a −15% y sigue sin cerrar). Con ϕ = 0,01 el financiamiento externo ya es 4% del PIB (contra 224% con crédito perfecto): es autarquía en la práctica.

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

Opciones (al principio de `correr_persistencia.m`):

| Opción | Qué hace | Por defecto |
|---|---|---|
| `grilla` | `'chica'` (80 × 21) o `'completa'` (250 × 35, la de los números del trabajo) | `'chica'` |
| `gammas` | persistencias a correr | 0,75 a 0,99 (9 valores) |
| `phi_bajo` | crédito malo | 0,10 |
| `recalibrar` | persistencias para el chequeo de robustez (ver abajo) | ninguna |
| `continuacion` | pasos para mover β en ese chequeo (más pasos para γ muy alto) | 1 |
| `barrer_phi` | valores de ϕ para el experimento de BKS con la persistencia calibrada (ver abajo) | ninguno |

Resultados: con grilla chica en `resultados_prueba/persistencia_chica/`, con la completa en `resultados/persistencia_completa/`. Guarda:

- `punto1.csv` y `punto1.mat`: la tabla de pérdidas por persistencia (y en el `.mat`, todos los equilibrios);
- `punto1_tabla.tex`: la tabla de pérdidas, lista para pegar en el Overleaf;
- `punto1_calibracion.tex`: los momentos del benchmark (dato contra modelo), sacados del equilibrio con crédito perfecto y γ calibrado;
- `punto1_perdidas.png`: el gráfico, con el mismo estilo que los del punto 2 (azul = servicios, naranja = industria).
- `punto1_tasa.png`: la tasa de interés de equilibrio según γ, con crédito perfecto y con crédito malo (con `barrer_phi`, a la derecha, según ϕ);
- con `barrer_phi`: `punto1_phi.csv`, `punto1_phi.mat` y `punto1_phi.tex`, la tabla del experimento de BKS.

Con la grilla chica son unos 10 minutos. Con la completa son 18 equilibrios: unas 2 horas en Octave (menos en MATLAB).

| Archivo | Qué hace |
|---|---|
| `persistencia/punto1.m` | Resuelve los equilibrios para cada γ, con ϕ = 1 y con `phi_bajo`, y arma la tabla de pérdidas. |
| `persistencia/guardar_punto1.m` | Imprime y guarda la tabla, los umbrales, las tablas para el Overleaf y el gráfico. |
| `persistencia/grafico_punto1.m` | El gráfico. |
| `persistencia/robustez.m` | Chequeo de robustez: recalibra β para cada γ y repite la comparación. |
| `persistencia/guardar_robustez.m` | Tabla de robustez (`punto1_robustez.tex`) y gráfico con los puntos recalibrados. |
| `persistencia/grafico_tasa.m` | Gráfico de la tasa de interés (`punto1_tasa.png`). |
| `persistencia/barrido_phi.m` | El experimento de BKS: con γ calibrado, baja ϕ desde 1 hasta casi 0. |
| `persistencia/guardar_phi.m` | Tabla del barrido en ϕ (`punto1_phi.tex`) y gráfico de la tasa con los dos paneles. |

Resultado con la grilla completa, corrido con este código (pérdida de PTF con ϕ = 0,10 contra ϕ = 1):

| γ | Años que dura una idea | Servicios | Industria |
|---|---|---|---|
| 0,75 | 4 | 30,4% | 57,2% |
| 0,80 | 5 | 27,4% | 56,9% |
| 0,85 | 6,7 | 23,5%* | 56,3%* |
| 0,895 (calibrado) | 9,5 | 18,8% | 54,9% |
| 0,92 | 12,5 | 15,5% | 53,2% |
| 0,95 | 20 | 11,0% | 49,5% |
| 0,97 | 33 | 7,1% | 44,1% |
| 0,98 | 50 | 4,0% | 41,2% |
| 0,99 | 100 | 1,0% | 36,5% |

En servicios la pérdida baja del 10% cuando una idea dura unos 23 años (γ ≈ 0,956). En industria no baja del 10% ni con ideas que duran 100 años: el costo fijo exige tanta riqueza propia que el autofinanciamiento no alcanza.

\* Con γ = 0,85 y crédito malo el equilibrio no baja de un error de 0,4% en los mercados (saltos de la grilla); el resto de los puntos cierra con error menor a 0,02%. Para estos puntos difíciles conviene `maxit = 15` y `maxit_hogares = 80` en las opciones de `punto1.m`.

**Al mover γ cambian también otros momentos del benchmark** (comentario de Danilo: en BKS γ se calibra junto con los demás parámetros). `punto1_momentos.tex` lo muestra: con crédito perfecto, los tamaños casi no cambian (servicios entre 14,2 y 14,3 empleados; industria entre 45 y 50) y el empleo del 10% más grande tampoco (0,63). Lo que sí cambia es la tasa de cierre (de 24% con γ = 0,75 a 1% con γ = 0,99, por definición) y la tasa de interés (de 3,8% a 6,9%).

**Chequeo de robustez: recalibrar.** Con crédito perfecto y dados los precios, la producción no depende de γ: si la tasa de interés sigue en 4%, los tamaños, el peso de la industria y el top 10% quedan iguales que en el benchmark. Recalibrar es entonces elegir β para cada γ de modo que r siga en 4% (`recalibrar` en `correr_persistencia.m`; la tasa de cierre no se puede mantener porque la fija γ). Con la grilla completa:

| γ | β recalibrado | PTF servicios: todo fijo / recalibrado | PTF industria: todo fijo / recalibrado |
|---|---|---|---|
| 0,80 | 0,919 | 27,4% / 27,2% | 56,9% / 57,0% |
| 0,95 | 0,928 | 11,0% / 11,3% | 49,5% / 49,8% |
| 0,97 | 0,934 | 7,1% / 7,7% | 44,1% / 44,2% |

Las pérdidas cambian menos de un punto. Con γ = 0,99 el β recalibrado es 0,946 y el equilibrio con crédito malo es muy difícil de resolver (conviene `continuacion` alto).

**Por qué sube la tasa con γ.** Con crédito perfecto, dados los precios, la producción no depende de γ: lo que cambia es el ahorro. Si una idea dura poco, el que tiene una buena idea sabe que esos ingresos son pasajeros y ahorra mucho para cuando la pierda; si dura mucho, el ingreso es casi permanente y ahorra menos. Menos ahorro, tasa más alta. Con crédito malo la tasa queda cerca de −4% y sube hacia 0 con ideas de 100 años, cuando la *misallocation* casi desaparece (`punto1_tasa.png`).

**El experimento de BKS (ϕ → 0).** BKS comparan ϕ = 1 con ϕ = 0. Con `barrer_phi = [0.05 0.02 0.01]` (o la lista entera) se repite ese experimento con la persistencia calibrada. Cada equilibrio arranca del ϕ anterior. Grilla completa:

| ϕ | Fin. externo / PIB | r | PTF servicios | PTF industria | PIB |
|---|---|---|---|---|---|
| 1 | 2,24 | 4,0% | – | – | – |
| 0,10 | 0,34 | −4,3% | 18,8% | 54,9% | 49,1% |
| 0,05 | 0,17 | −4,7% | 19,8% | 56,8% | 51,0% |
| 0,02 | 0,07 | −5,2% | 20,4% | 57,9% | 52,1% |
| 0,01 | 0,04 | −6,1% | 20,6% | 58,2% | 52,4% |

Las pérdidas convergen: con ϕ = 0,01 la industria pierde 58% (BKS: 55%) y servicios 21% (BKS: 26%). La diferencia en servicios no viene de ϕ (de 0,10 a 0,01 suma 2 puntos). Tampoco viene de los parámetros: con los de la Tabla 2 de BKS (κ_M = 4,68, γ = 0,89, ψ = 0,91, β = 0,92) da 21,1% en servicios y 56,7% en industria. Tampoco es el shock logit: con `xi = 0.01` la pérdida no cambia. Lo que queda es la implementación numérica. El candidato principal es cómo se discretiza la Pareto de habilidades (corte y grilla), que BKS no detallan: con un corte más alto (z_max = 17 en vez de 7) las pérdidas se mueven varios puntos, pero los tamaños se van lejos de los datos. Con `barrer_phi` vacío no se corre (tarda unos 8 minutos por ϕ con la grilla completa).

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
   - **corrige los precios** de cada año según el exceso de demanda de ese año, usando cómo responden los mercados a los precios en el estado final (un jacobiano "de corto plazo"). La corrección está amortiguada y es adaptativa: si en algún año el exceso cambia de signo entre iteraciones (oscila), ese año se corrige más suave. Además, la corrección de cada año se promedia con la de los años vecinos (opción `suavizar` de `transicion.m`, 0,5 por defecto), para que no oscile año contra año.
3. **Las medidas.** Con `medidas.m`, PTF por sector, PIB, capital y financiamiento externo de cada año, y las vidas medias con `vida_media.m`.

### Opciones (al principio de `correr_transicion.m`)

| Opción | Qué hace | Por defecto |
|---|---|---|
| `grilla` | `'chica'` (80 nodos de riqueza × 21 de talento), `'intermedia'` (150 × 27) o `'completa'` (250 × 35) | `'chica'` |
| `prueba_quieta` | `true`: ϕ no cambia y la economía arranca en su estado estacionario. Tiene que quedarse quieta: una sola iteración, con el error del estado estacionario. **Correrlo primero cada vez que se toque el código.** | `false` |
| `chequeo_horizonte` | `true`: repite el primer γ con T = 150 (arrancando del camino de T = 125) y pone las dos filas en la tabla. Si dan lo mismo, T = 125 alcanza. | `false` |
| `retomar` | `true`: arranca desde el camino de precios guardado de una corrida anterior (misma grilla, γ, T y ϕ). En cada iteración se guarda un *checkpoint* en la carpeta de resultados, así que una corrida se puede cortar con Ctrl+C y retomar después sin perder lo avanzado. | `false` |
| `phi_ini`, `phi_fin` | crédito antes y después del shock | 1 y 0,10 |
| `gammas` | persistencias a correr | 0,895, 0,92 y 0,95 |
| `T` | años de la transición | 125 |
| `tol` | error máximo de los mercados en todos los años. Con la grilla chica, 1e-3 (con 5e-4 los números no cambian). Con la intermedia, 2e-3: el mercado de trabajo tiene un piso de ruido cerca de 1e-3 a 2e-3, porque grupos de gente cambian de ocupación de golpe. | 1e-3 |

Resultados: con grilla chica en `resultados_prueba/transicion_chica/`, con las otras en `resultados/transicion_<grilla>/`. Guarda la tabla (`punto2.csv`), los caminos completos (`punto2.mat`, en `res(i).S`) y tres gráficos (`punto2_caminos.png`: PTF de cada sector año por año, relativa al estado anterior al shock; `punto2_ajuste.png`: fracción del ajuste recorrida desde el año del shock, que muestra solo la velocidad; `punto2_vida_media.png`: vida media contra persistencia). **Guarda después de cada γ**: si la corrida se corta, lo terminado no se pierde.

### Cuánto tarda

Lo caro es el paso de Bellman, que crece con (nodos de riqueza)² × (nodos de talento)².

| Grilla | Por iteración (MATLAB) | Iteraciones | Por γ | Uso |
|---|---|---|---|---|
| Chica | ~75 s | 25–30 | ~35 min | pruebas |
| Intermedia | 2,5–5 min (medido) | 40–70 | ~3 h | números del trabajo |
| Completa | ~10–30 min (estimado) | ? | más de 10 h | inviable para varios γ |

Con la grilla intermedia los tres γ corrieron en una noche (unas 8 horas). **Para corridas largas:** desactivar la suspensión de Windows (Configuración → Sistema → Inicio/apagado y suspensión → "Nunca", enchufada), no cerrar la tapa de la notebook y cerrar Chrome (con la memoria llena, cada iteración tarda el doble).

Los estados estacionarios solos son rápidos con cualquier grilla (segundos con la chica, minutos con la completa).

### Funciones de la transición

| Archivo | Qué hace |
|---|---|
| `transicion/transicion.m` | El motor: dadas las dos fotos, calcula el camino de precios que cierra todos los mercados todos los años. |
| `modelo_base/paso_distribucion.m` | Un paso de la ley de movimiento de la distribución (la misma matriz que `distribucion.m`, aplicada una vez). |
| `transicion/vida_media.m` | Años hasta que una variable hace la mitad del camino entre dos valores (interpola entre años). |
| `transicion/con_checkpoint.m` | Arma el nombre del archivo de *checkpoint* y, si `retomar = true`, carga el camino guardado. |
| `transicion/resumen.m` | Calcula e imprime las vidas medias de una transición. |
| `transicion/guardar.m` | Imprime y guarda la tabla y los caminos. |
| `transicion/grafico_punto2.m` | Los tres gráficos. |
| `transicion/evaluar_camino.m` | Excesos de demanda y agregados de cada año para un camino de precios dado (lo mismo que hace `transicion.m` en cada iteración). |
| `transicion/descomponer.m` | Separa la pérdida de PTF de un año en mala asignación del capital y mala selección (ver paso 4). |
| `transicion/grafico_descomposicion.m` | Los gráficos de la descomposición. |

### Resultados

Corte del crédito de ϕ = 1 a ϕ = 0,10. Años hasta la mitad del camino, **grilla intermedia** (entre paréntesis, la chica):

| γ | Años que dura una idea | PTF industria | Capital | PTF servicios, desde el impacto | PTF industria, desde el impacto | Error |
|---|---|---|---|---|---|---|
| 0,895 | 9,5 | 11,8 (12,2) | 15,7 (15,1) | 29,9 (28,6) | 16,7 (16,9) | 1,7e-3 |
| 0,92 | 12,5 | 16,1 (16,2) | 19,6 (18,6) | 29,2 (24,8) | 21,8 (22,1) | 1,9e-3 |
| 0,95 | 20 | 25,8 (26,2) | 32,1 (29,4) | 10,9 (10,5) | 33,4 (33,9) | 1,95e-3 |

Qué sale:

- **Industria: el *trade-off* de Moll.** Con más persistencia pierde menos a largo plazo, pero tarda mucho más en llegar: 12, 16 y 26 años para la mitad del camino. En el año del shock cae poco (10–13%): la pérdida viene de que los empresarios industriales ricos van perdiendo su talento y los talentosos que los reemplazan no tienen la riqueza que exige el costo fijo. Es muy robusta a la grilla (cambia menos de medio año).
- **Servicios: cae de más.** En el año del shock la PTF cae 23–30%, por debajo de su nuevo nivel de largo plazo, y después se recupera. Motivo: el salario cae de golpe y mucha gente poco talentosa se vuelve empresaria en servicios (con γ = 0,895, los empresarios de servicios pasan de 5,0% a 7,8% de la población en el impacto). Por eso la medida de Moll (mitad del camino desde el estado inicial) da 0 años para servicios. La medida útil es **desde el impacto**. Con más persistencia, servicios se recupera más rápido al principio y más lento después: en el gráfico de la fracción del ajuste, las curvas se cruzan cerca de los 36 años.
- **Capital:** 16 a 32 años. Moll encuentra entre 15 y 25.

**Los quiebres eran de la grilla de talento.** Las curvas de esta tabla tienen un quiebre cerca del año 27 (γ = 0,895) y del 34 (γ = 0,92). No vienen de la grilla de riqueza (aparecen igual con la chica y con la intermedia), sino de la de talento: `grilla_talento.m` junta al 70% menos talentoso en una sola celda, porque con crédito perfecto nunca son empresarios. Con crédito malo y la tasa cerca de −4,9%, a los ricos de esa celda les conviene operar, y como todos tienen el mismo talento entran todos el mismo año. Partiendo esa celda en cinco el quiebre desaparece y los resultados casi no cambian: ver el **paso 5**, que tiene los números que van al informe.

**Si una corrida se traba** (el error oscila durante muchas iteraciones sin bajar): cortarla con Ctrl+C y volver a correrla con `retomar = true`. Ojo: al retomar, la amortiguación arranca de nuevo y el error sube unas iteraciones antes de volver a bajar.

## Paso 4: la descomposición (capital contra selección)

`correr_descomposicion.m` separa la pérdida de PTF de cada sector, año por año de la transición, en los dos canales de BKS (como su figura 4, pero en la dinámica). No vuelve a calcular la transición: toma los precios de `punto2.mat`, recalcula una vez los agregados de cada año (`evaluar_camino.m`) y calcula dos PTF contrafácticas (`descomponer.m`):

- **Capital reasignado:** los mismos empresarios activos, con el mismo capital y trabajo del sector, repartidos de forma eficiente. La diferencia con la PTF observada es la **mala asignación del capital**.
- **Capital y talento reasignados:** la misma cantidad de empresarios, pero los más talentosos de la población. La diferencia con la anterior es la **mala selección de quién opera**.

Con rendimientos decrecientes, el reparto eficiente tiene forma cerrada (capital y trabajo proporcionales a z^(1/(1−α−θ))). Chequeo: con crédito perfecto las dos contrafácticas dan igual que la observada.

Opciones arriba del script: `grilla` y `archivo` (el `punto2.mat` de la corrida). Tarda unos 10 minutos con la chica y 30 con la intermedia. Guarda `descomposicion.mat`, `descomposicion_caminos.png` y `descomposicion_partes.png` en la carpeta del archivo.

Resultados (grilla intermedia; con la chica son casi iguales), en % de la brecha de PTF contra el estado anterior al shock:

| Sector, γ = 0,895 | Año 0 | Año 10 | Año 30 | Largo plazo |
|---|---|---|---|---|
| Servicios: capital / selección | 81 / 12 | 86 / 13 | 93 / 14 | 107 / 15 |
| Industria: capital / selección | 119 / 27 | 38 / 75 | 29 / 76 | 26 / 76 |

- **A largo plazo coincide con BKS:** en servicios casi todo es capital (ellos: 90%); en la industria, más de la mitad es selección.
- **Lo nuevo es la dinámica de la industria:** en el shock la pérdida es de capital (los mismos empresarios, de golpe restringidos); en unos 10 años la selección pasa a explicar el 70–75%. Con más persistencia ese giro es más lento (γ = 0,95: 69% a los 10 años, contra 75%).
- Lo que no explican los dos canales (puede ser negativo) es el tercer canal de BKS: la cantidad de empresarios y su escala.

## Paso 5: la grilla de talento fina (los números del informe para el punto 2)

### Por qué

`modelo_base/grilla_talento.m` pone al 70% menos talentoso de la población en **una sola celda** (`s_hi = 0.30`; talento entre 1 y 1,28, nodo en 1,12). Con crédito perfecto está bien, porque nunca operan. Pero después del corte del crédito, con la tasa en −4,9%, a los ricos de esa celda les conviene montar una empresa aunque no tengan talento: en el año del shock son el 43% de los empresarios de servicios, y hacia el año 27 entran a la industria. Como en el modelo todos los de la celda tienen el mismo talento, entran **todos el mismo año**, y eso arma el quiebre de las curvas. El mecanismo es real (es el canal de selección de BKS); el escalón es de la discretización.

### Qué cambia

`grilla_fina/grilla_talento.m` parte esa celda en **cinco**, de igual ancho en talento (nodos entre 1,03 y 1,25). El resto de la grilla queda idéntico si se agregan 4 nodos por sector (21 → 25 en la chica, 27 → 31 en la intermedia), y el tamaño medio de empresa de la celda se conserva.

**Con crédito perfecto los momentos calibrados son exactamente los mismos** (tamaños, peso de la industria, cierre, salario), así que no hay que recalibrar.

Los archivos originales no se tocan. Los scripts nuevos ponen `grilla_fina/` adelante en el path mientras corren y la sacan al terminar:

| Archivo | Qué hace |
|---|---|
| `grilla_fina/grilla_talento.m` | La grilla de talento con la celda de abajo partida en cinco. |
| `correr_transicion_grilla_fina.m` | Igual que `correr_transicion.m`, con la grilla fina. Guarda en `transicion_<grilla>_grilla_fina<etiqueta>/`. Opción nueva: `etiqueta`, un sufijo para la carpeta (por ejemplo `'_argentina'`), para no pisar el punto 2. |
| `correr_descomposicion_grilla_fina.m` | Igual que `correr_descomposicion.m`, con la grilla fina. |
| `correr_transicion_argentina_fina.m` | Las transiciones del punto 3 con la grilla fina (ver "Punto 3 con la grilla fina", más abajo). |
| `correr_argentina.m` | El ϕ argentino y las pérdidas del punto 3. Usa la grilla fina por defecto (opción `talento_fino`). |

**Ojo:** si una corrida se corta con Ctrl+C, antes de correr cualquier otro script hay que ejecutar `rmpath(fullfile(pwd, 'grilla_fina'))`, para volver a la grilla original.

### Convergencia con la grilla intermedia

Con la grilla intermedia fina la transición oscila más que con la original: el error queda dando vueltas entre 3 y 10 × 10⁻³ en ciclos de unas 10 iteraciones, siempre en el mercado de trabajo y en años lejanos (35 a 120). Probablemente porque las cinco celdas nuevas tienen mucha gente casi indiferente entre operar y no, y cada una cambia de decisión en un año distinto. Se resolvió así: **tolerancia de 4e-3**, cortando con Ctrl+C justo después de una iteración con error bajo y retomando (`retomar = true`), que termina en la primera iteración. Con ese error las medidas no cambian (se comparó con la chica fina, que llegó a 1e-3).

### Resultados (grilla intermedia fina, los que van al informe)

Corte del crédito de ϕ = 1 a ϕ = 0,10:

| γ | Años de una idea | Cambio en el año 0, servicios / industria | Años hasta quedar cerca del final, servicios / industria | Capital, vida media | Error |
|---|---|---|---|---|---|
| 0,895 | 9,5 | 156% / 24% | 50 / 36 | 15,7 | 3e-3 |
| 0,92 | 12,5 | 171% / 23% | 59 / 45 | 19,6 | 4e-3 |
| 0,95 | 20 | 209% / 21% | 88 / 70 | 32,2 | 4e-3 |

"Cambio en el año 0" es la fracción del cambio total que ya ocurre en el año del shock (en servicios pasa de 100% porque se pasa de largo). "Cerca del final" es quedar a menos del 10% del cambio total, sin volver a salir. Estas medidas sirven para comparar sectores; la vida media (mitad del camino) sirve solo para comparar persistencias dentro de un sector, porque en la industria mide una caída y en servicios una recuperación.

Vidas medias, para comparar con el paso 3: industria 11,5 / 15,6 / 25,3 años; capital 15,7 / 19,6 / 32,2; servicios desde el impacto 27,3 / 24,8 / 10,4. Industria y capital casi no cambian; servicios se recupera unos 3 o 4 años antes, porque ya no está el escalón.

**Descomposición** (`correr_descomposicion_grilla_fina.m`), en % de la brecha de PTF:

| | γ | Año 0 | Año 10 | Largo plazo |
|---|---|---|---|---|
| Industria, capital / selección | 0,895 | 117 / 27 | 38 / 75 | 25 / 76 |
| | 0,92 | 115 / 25 | 38 / 72 | 23 / 78 |
| | 0,95 | 109 / 22 | 37 / 68 | 19 / 80 |
| Servicios, selección | los tres | 12 | 12–13 | 14–15 |

**Otros resultados que no salen de la tabla:**

- **El salario no se recupera:** cae 23% en el año del shock y sigue cayendo con el capital hasta perder 64%. Servicios se recupera porque salen los empresarios menos productivos (de 7,8% a 5,9% de la población) y los talentosos se autofinancian y crecen, no por el salario.
- **Horizonte:** con la grilla chica fina y γ = 0,895, extender T de 125 a 150 años no cambia nada (diferencias menores a 0,003% en todas las variables).

Resultados en `resultados/transicion_intermedia_grilla_fina/` (no se suben a GitHub).

### Punto 3 con la grilla fina (Tomás)

Todo el punto 3 se volvió a correr con la grilla fina, y estos son los números que van al informe. Cambian muy poco respecto de la grilla original, menos de 0,2 puntos en las pérdidas y en las ganancias de la transición. Las secciones 3.1 a 3.8 de "Lo que falta" quedan como registro de cómo se llegó, con los números de la grilla original.

**Estados estacionarios.** `correr_argentina.m` usa la grilla fina por defecto (opción `talento_fino`) y guarda en carpetas que terminan en `_grilla_fina`. Las opciones se pueden fijar al llamarlo, sin editar el archivo. Para la grilla completa, con la persistencia de EE.UU. y con la argentina,

```
matlab -batch "grilla = 'completa'; correr_argentina"
matlab -batch "grilla = 'completa'; gamma = 0.845; guess_barrido = [-0.0416 0.6062 0.7400]; phis = 0.10:-0.01:0.07; correr_argentina"
```

La segunda arranca el barrido desde los precios de ϕ = 0,10 con γ = 0,845, porque desde los de siempre se traba (ver 3.7). Tardaron 54 minutos y 3 horas y 20 minutos, con otras corridas en paralelo. Con γ = 0,845, ϕ = 0,10 no convergió del todo (error 2,6e-4) y quedó afuera de la interpolación, igual que con la grilla original. La tabla muestra la pérdida contra ϕ = 1 con la grilla completa.

| | γ de EE.UU., original | γ de EE.UU., fina | γ argentino, original | γ argentino, fina |
|---|---|---|---|---|
| ϕ argentino | 0,0816 | 0,0816 | 0,0830 | 0,0830 |
| PIB | −49,8% | −49,8% | −54,3% | −54,3% |
| PTF agregada | −29,8% | −29,8% | −33,7% | −33,7% |
| PTF servicios | −19,1% | −19,3% | −24,3% | −24,5% |
| PTF industria | −55,6% | −55,4% | −57,0% | −56,8% |
| Tasa de interés con el ϕ argentino | −4,4% | −4,5% | −4,3% | −4,4% |
| Empleados por establecimiento, industria | 77,9 | 77,7 | 69,5 | 69,0 |

Con ϕ = 1 las dos grillas dan exactamente lo mismo. La grilla chica fina da ϕ = 0,0820 y 0,0830, con pérdidas a menos de un punto de las de la completa. Resultados en `resultados/argentina_completa_grilla_fina/` y `resultados/argentina_completa_gamma0.845_grilla_fina/`, y los de la chica en `resultados_prueba/`.

**Transiciones.** `correr_transicion_argentina_fina.m` es una copia de `correr_transicion_grilla_fina.m` con las opciones de Argentina (ϕ de 0,082 a 0,5, el `guess` de 3.4 y la etiqueta `'_argentina'`), así no se tocan las del punto 2. Las opciones también se fijan al llamarlo.

```
matlab -batch "correr_transicion_argentina_fina"
matlab -batch "phi_ini = 0.083; gammas = 0.845; etiqueta = '_argentina_gamma0.845'; correr_transicion_argentina_fina"
```

Con γ = 0,895 convergió en 51 iteraciones (1 hora y media), con error 9e-4. Con γ = 0,845 quedó en el mismo ciclo que con la grilla original. Desde la iteración 26 el error va de 6,0e-3 a 9,7e-3, en el mercado de trabajo de los años 2 y 3. Se cortó justo después de la iteración 72 (error 6,15e-3) y se retomó con `retomar = true` y `tol = 6.5e-3`, que termina en la primera iteración y guarda ese camino. Sigue siendo preliminar. La tabla es con la grilla chica.

| | γ de EE.UU., original | γ de EE.UU., fina | γ argentino, original | γ argentino, fina |
|---|---|---|---|---|
| Ganancia de PTF de largo plazo | +26,2% | +26,1% | +29,7% | +29,6% |
| Ganancia de PTF servicios | +12,8% | +13,1% | +17,1% | +16,8% |
| Ganancia de PTF industria | +82,6% | +81,6% | +82,7% | +82,9% |
| Ganancia de PIB | +65,0% | +64,9% | +70,3% | +69,6% |
| Camino de la PTF hecho en el año del shock | 84% | 84% | 89% | 89% |
| Camino del PIB hecho en el año del shock | 34% | 34% | 38% | 38% |
| Años hasta la mitad del camino, capital | 10,4 | 10,4 | 9,5 | 9,3 |
| Brecha con ϕ = 1 recuperada | 62% | 62% | 58% | 58% |
| Error del camino de precios | 9e-4 | 9e-4 | 6,1e-3 | 6,1e-3 |

Resultados en `resultados_prueba/transicion_chica_grilla_fina_argentina/` y `..._argentina_gamma0.845/`. La robustez con el κ de BKS (3.5) sigue con la grilla original, como el resto del punto 1.

## Paso 6: extensión con economía abierta

`correr_transicion_abierta.m` repite el corte del crédito del punto 2 en una economía pequeña y abierta: la tasa queda fija en la del estado inicial (r* = 3,84%), sin riesgo país; la industria es transable y los servicios no; la diferencia entre la riqueza de los hogares y el capital son activos externos netos (B = A − K), y la cuenta corriente y el saldo comercial salen como residuo. Solo se buscan el salario y el precio de servicios de cada año. Usa la grilla fina y guarda en `resultados_prueba/transicion_<grilla>_abierta/abierta.mat`.

| Archivo | Qué hace |
|---|---|
| `economia_abierta/equilibrio_abierta.m` | Estado estacionario con la tasa fija (dos precios, dos mercados). |
| `economia_abierta/transicion_abierta.m` | Copia de `transicion.m` con la tasa fija y sin la condición del mercado de capitales. |

Resultados (grilla chica fina, γ = 0,895), largo plazo contra crédito perfecto:

| | Cerrada | Abierta |
|---|---|---|
| Tasa | −4,4% | 3,84% |
| Pérdida de PTF, industria | 54,8% | 8,7% |
| Pérdida de PTF, servicios | 18,8% | 14,3% |
| Pérdida de PIB | 49,7% | 34,7% |
| Activos externos / PIB | 0 | 4,5 |

Con la tasa fija ahorrar sigue rindiendo, los talentosos se autofinancian y no entran los ricos sin talento: la pérdida de la industria en la economía cerrada depende de que la tasa se desplome. Pero el capital se va al exterior de golpe (cae 66% en el año 0, porque en el modelo se alquila año a año, sin costos de ajuste) y el PIB cae igual. El país queda acreedor: en el estado estacionario la cuenta corriente es cero y el déficit comercial (~17% del PIB) es lo que cobra de intereses, NX = −r* B. Es la cota de movilidad perfecta del capital; con la elasticidad del spread a la deuda estimada para Argentina (García-Cicco, Pancrazi y Uribe, 2010) el país está mucho más cerca del caso cerrado.

## Lo que falta

### Punto 2 (Sebastián)

- [x] Programar la transición y probarla (se queda quieta; reproduce los números de la versión anterior).
- [x] Correr los tres γ con grilla chica y con grilla intermedia.
- [x] Descomposición capital contra selección en la transición.
- [x] Entender los quiebres de las curvas: eran de la celda inferior de la grilla de talento (paso 5).
- [x] Transición y descomposición con la grilla de talento fina, grilla intermedia (paso 5).
- [x] Chequeo de horizonte: T = 150 contra T = 125 (no cambia nada).
- [x] Extensión con economía abierta y tasa fija (paso 6).
- [ ] Escribir la sección de dinámica y resultados en el Overleaf, con los números de la grilla intermedia fina (paso 5) y la descomposición.
- [ ] Escribir la extensión de economía abierta en el Overleaf.

### Punto 3: Argentina (Tomás)

Los números de esta parte son con la grilla de talento original. Los del informe, con la grilla fina, están en el paso 5 ("Punto 3 con la grilla fina").

**3.1. El dato.** El financiamiento externo sobre PIB de Argentina con la definición de BKS (crédito privado + bonos privados + capitalización bursátil × 0,33, el cociente libro/mercado que usan ellos) da **0,28 en 1991–2000**.

*La definición* está en la nota 9 de BKS (AER 2011; no está en el working paper de NBER). Usan datos de La Porta et al. (1998), Rajan y Zingales (1998) y Beck, Demirgüç-Kunt y Levine (2000), y multiplican la capitalización bursátil por 0,33, el cociente libro/mercado promedio, porque el valor contable es lo más parecido al capital financiado del modelo. No ajustan por crédito al consumo (en EE.UU. es el 9% del crédito privado en los 90). El paper no informa el valor de Argentina ni el período: el 0,28 sale de reconstruirlo. En los datos, EE.UU. da 2,5 (el modelo con ϕ = 1, 2,3) y los quintiles de países van de 0,1 a 2,1.

*La reconstrucción*, con las series del Banco Mundial (Global Financial Development Database y WDI, bajadas de su API el 14/12/2026), está en `datos/financiamiento_externo_argentina.csv` (en % del PIB):

| Componente | Código | Años |
|---|---|---|
| Crédito al sector privado | `FS.AST.PRVT.GD.ZS` (igual a `GFDD.DI.12` hasta 2017) | 1990–2025, falta 2018 |
| Capitalización bursátil | `CM.MKT.LCAP.GD.ZS` (igual a `GFDD.DM.01`) | 1990–2022 |
| Bonos privados domésticos | `GFDD.DM.03` | 2009–2020 |
| Bonos privados internacionales | `GFDD.DM.05` | 1991–2020 |

Promedios por período (crédito C, bolsa B, bonos domésticos D e internacionales I):

| Período | C | B | C + 0,33 B | + D | + D + I |
|---|---|---|---|---|---|
| 1991–2000 | 20,2% | 15,3% | 0,25 | (sin dato) | **0,28** |
| 2003–2007 | 11,2% | 23,6% | 0,19 | (sin dato) | 0,23 |
| 2008–2015 | 13,8% | 10,6% | 0,17 | 0,21 | 0,22 |
| 2016–2019 | 14,7% | 11,5% | 0,19 | 0,24 | 0,27 |
| 2020–2022 | 14,0% | 8,4% | 0,17 | 0,22 | 0,27 |

Para 1991–2000, crédito + 0,33 × bolsa + bonos da 0,285, así que el 0,28 se reproduce. Ojo con dos cosas:

- **Los bonos de los 90.** Los bonos privados domésticos de esos años no están en la API. Están en el archivo de la Financial Structure Database (variable de bonos privados), que hay que bajar de la página del Banco Mundial. Sin bonos da 0,25 (cota inferior).
- **Comparar períodos.** Los bonos domésticos aparecen recién en 2009, así que la única medida comparable entre períodos es C + 0,33 B (0,25 en los 90 y 0,17–0,19 después). Para esos valores el barrido tiene que llegar a ϕ = 0,04 (con la grilla chica, 0,17 corresponde a ϕ ≈ 0,05).

Otra salvedad para el informe: en Argentina el crédito al consumo (tarjetas, personales) pesa más que el 9% de EE.UU., así que el crédito privado sobrestima el financiamiento a empresas. Se puede chequear con los datos del BCRA por tipo de préstamo.

**3.2. El ϕ argentino.** Es el ϕ con el que el financiamiento externo sobre PIB del modelo (`medidas.m`, campo `ExtFin_GDP`) iguala al dato. Con ϕ = 0,10 el modelo da 0,34, así que el ϕ argentino está por debajo de 0,10, donde el equilibrio cuesta más (la tasa de interés se acerca a −δ).

`correr_argentina.m` hace 3.2 y 3.3:

```matlab
correr_argentina
```

1. Resuelve el equilibrio con crédito perfecto (ϕ = 1), para comparar.
2. Barre ϕ hacia abajo (`phis`), usando cada solución como punto de partida de la siguiente. Sale la curva de ϕ contra financiamiento externo / PIB.
3. Para cada dato, interpola ϕ en la curva y lo confirma resolviendo el equilibrio en ese ϕ. Si el ratio del modelo queda a más de `tol_dato` del dato, corrige y vuelve a interpolar (`calibrar_phi.m`, hasta 4 intentos). Los ϕ que no convergen se avisan y no se usan para interpolar.
4. Imprime y guarda la tabla de ϕ = 1 contra el ϕ argentino (3.3).

| Opción | Qué hace | Por defecto |
|---|---|---|
| `grilla` | `'chica'`, `'intermedia'` o `'completa'` | `'chica'` |
| `datos`, `periodos` | financiamiento externo / PIB de Argentina y el nombre de cada período. Se pueden poner varios, uno por período: el barrido se hace una sola vez | 0,28 y `'1991-2000'` |
| `phis` | barrido de ϕ, de mayor a menor. Tiene que llegar por debajo del dato más bajo: para datos más chicos, agregar ϕ más chicos | 0,10 a 0,05, de a 0,01 |
| `tol_dato` | distancia máxima entre el ratio del modelo y el dato | 0,002 |
| `gamma` | la persistencia (ver 3.7). Vacío deja la de `parametros.m` | vacío |
| `talento_fino` | `true` usa la grilla de talento fina del paso 5 | `true` |
| `guess_barrido` | precios (r, w, pS) de partida del barrido de ϕ | `[-0.043 0.643 0.726]` |

Todas se pueden fijar antes de llamar al script, por ejemplo `matlab -batch "grilla = 'completa'; correr_argentina"`.

Resultados: con grilla chica en `resultados_prueba/argentina_chica/`, con las otras en `resultados/argentina_<grilla>/` (con `gamma` se agrega `_gamma<valor>`, y con `talento_fino` la carpeta termina en `_grilla_fina`). Guarda la tabla (`argentina_tabla.csv`), la curva (`argentina_curva.csv`: ratio, precios y PTF de cada ϕ), todo junto en `argentina.mat` y el gráfico de la curva con el dato (`argentina_curva.png`). Las funciones están en `argentina/`: `resolver_phi.m` (un equilibrio y sus medidas), `calibrar_phi.m`, `tabla_argentina.m` y `grafico_argentina.m`.

Con la grilla completa tarda unos 32 minutos (4 a 5 minutos por equilibrio); con la chica, menos de 3. Resultado con la grilla completa; todos los ϕ convergen (error ≤ 6e-5):

| ϕ | 0,10 | 0,09 | 0,08 | 0,07 | 0,06 | 0,05 |
|---|---|---|---|---|---|---|
| Financiamiento externo / PIB | 0,338 | 0,306 | 0,275 | 0,242 | 0,208 | 0,175 |
| Tasa de interés | −0,043 | −0,044 | −0,044 | −0,045 | −0,046 | −0,047 |

Interpolando sale ϕ = 0,0816, y el equilibrio en ese ϕ da exactamente 0,280: **ϕ argentino = 0,082** (con la grilla chica, 0,0822). En esta zona la curva es casi una recta.

**3.3. Cuánto pierde Argentina.** Lo hace `correr_argentina.m` (tabla `argentina_tabla.csv`). Grilla completa, ϕ = 0,082 contra ϕ = 1:

| | ϕ = 1 | ϕ = 0,082 | Cambio |
|---|---|---|---|
| Tasa de interés | 0,040 | −0,044 | |
| PIB | 3,38 | 1,70 | −50% |
| PTF agregada | 1,56 | 1,09 | −30% |
| PTF servicios | 1,37 | 1,11 | −19% |
| PTF industria | 1,55 | 0,69 | −56% |
| Empleados por establecimiento, industria | 46,7 | 77,9 | |

La grilla chica da lo mismo redondeado. Es casi igual que con ϕ = 0,10 (−29%, −19% y −55%, paso 1): en esta zona el financiamiento externo cambia mucho con ϕ, pero la PTF casi no se mueve. Entonces, aunque un error en el dato mueve bastante el ϕ, las pérdidas casi no cambian.

**3.4. La transición argentina.** **La mejora tiene que ser parcial, no hasta ϕ = 1.** Con ϕ = 1 la restricción desaparece y la asignación es eficiente enseguida: no hay transición lenta de la PTF (solo se acumula capital). La transición lenta aparece solo si la restricción sigue activa. Por eso, como en Buera y Shin (2013), una mejora parcial, por ejemplo del ϕ argentino a 0,5 (y, si da el tiempo, a 0,3 para comparar). Con `correr_transicion.m`, cambiando arriba:

```matlab
phi_ini = phi_arg;      % el valor de 3.2
phi_fin = 0.5;          % mejora parcial del credito
gammas  = 0.8952427665804356;
```

Ojo: el script usa como punto de partida del equilibrio `[-0.043 0.643 0.726]` para cualquier ϕ < 1, que es el de ϕ = 0,10. Para `phi_fin = 0.5` puede tardar o no converger: en ese caso, cambiar esa línea (`guess = ...`) por precios más cercanos (resolver antes el equilibrio con ϕ = 0,5 suelto y usar sus precios). Con `phi_ini` bajo la transición puede necesitar más iteraciones que la del punto 2. Primero `prueba_quieta = true` con `phi_fin = phi_arg` para confirmar que se queda quieta.

*Cómo se corrió.* Grilla chica, `phi_ini = 0.082`, `phi_fin = 0.5`, γ = 0,895 y T = 125. La prueba quieta con ϕ = 0,082 da una iteración con error 3,5e-5. Para ϕ = 0,5 se usó como punto de partida `[-0.0143 1.2951 0.9930]`, los precios de su estado estacionario con la grilla chica, que se sacan bajando ϕ de a poco desde 1 (con ϕ = 0,4: `[-0.0323 1.1480 0.9448]`; con ϕ = 0,3: `[-0.0368 0.9560 0.8690]`). En `correr_transicion.m`: `guess = @(phi) (phi >= 1)*[0.04 o.w o.pS] + (phi < 1 && phi >= 0.4)*[-0.0143 1.2951 0.9930] + (phi < 0.4)*[-0.043 0.643 0.726];`. Convergió en 51 iteraciones (1 h 50 min con otras corridas en paralelo), error 9e-4; el error oscila un buen rato entre 1e-3 y 6e-3 antes de bajar. Resultados en `resultados_prueba/transicion_argentina_chica/` (la carpeta de salida se cambió para no pisar la del punto 2).

*Resultado (grilla chica, γ = 0,895).* Del ϕ argentino a ϕ = 0,5:

| | Antes (ϕ = 0,082) | Año del shock | Máximo | Largo plazo (ϕ = 0,5) | Ganancia de largo plazo |
|---|---|---|---|---|---|
| PTF agregada | 1,098 | 1,339 | 1,452 (año 5) | 1,385 | +26% |
| PTF servicios | 1,111 | 1,267 | 1,324 (año 5) | 1,254 | +13% |
| PTF industria | 0,684 | 1,052 | 1,313 (año 4) | 1,249 | +83% |
| PIB | 1,697 | 2,069 | | 2,800 | +65% |
| Capital | 3,69 | 3,69 | | 8,26 | +124% |
| Tasa de interés | −4,4% | 1,3% | 2,5% (año 5) | −1,4% | |

Qué sale:

- **La PTF responde enseguida.** En el año del shock la PTF agregada ya hizo el 84% del camino, y la industria el 65%. Con la medida de Moll (mitad del camino desde el estado inicial) da 0 años para la PTF de los dos sectores; desde el impacto, la industria tarda 0,7 años. Es la asimetría con el punto 2: un corte del crédito tarda 12 años en hacer la mitad del camino en la industria, porque los empresarios ricos sin talento siguen produciendo hasta que pierden la idea. Una mejora actúa enseguida, porque los talentosos que ya están pueden pedir prestado más desde el primer año.
- **La PTF se pasa.** Desde el año 1 la PTF agregada está por encima de su nuevo largo plazo (servicios desde el año 0, industria desde el 2) y después baja despacio: el máximo es en el año 5, +32% contra el inicial y +5% contra el largo plazo, y en el año 40 todavía no terminó de bajar. Motivo: la tasa de interés salta de −4,4% a +1,3% y sube hasta 2,5%, porque hay mucha demanda de crédito y todavía poco capital. Con la tasa positiva, a los empresarios poco talentosos les conviene prestar en vez de producir: los empresarios pasan de 5,8% a 4,0% de la población en servicios y de 0,32% a 0,12% en industria (año 5), y quedan los más talentosos. A medida que se acumula capital la tasa baja a −1,4% y algunos vuelven a entrar (industria 0,14%).
- **El PIB es más lento**, por el capital: el capital tarda 10,4 años en hacer la mitad del camino.
- Por la sobrerreacción, la medida "desde el impacto" de servicios (35 años) no sirve: mide la vuelta desde el pico, no el ajuste.

**3.5. Robustez del punto 1.** Repetir `correr_persistencia.m` con el κ_M de BKS (4,68) en vez del nuestro (6,47), dejando todo lo demás fijo (en `parametros.m`, o en `punto1.m` después de `prm0 = parametros();`). Es un chequeo de sensibilidad, no una calibración nueva: con 4,68 la industria ya no tiene 47 empleados por establecimiento. La pregunta es si "la industria no baja del 10% de pérdida ni con γ = 0,99" depende de ese valor. Guardar en otra carpeta (opción `salida`) para no pisar los resultados.

*Resultado, grilla completa.* Pérdida de PTF con ϕ = 0,10 contra ϕ = 1.

| γ | Años | Serv, κ_M 6,47 | Serv, κ_M 4,68 | Ind, κ_M 6,47 | Ind, κ_M 4,68 |
|---|---|---|---|---|---|
| 0,895 | 9,5 | 18,8% | 18,7% | 54,9% | 52,9% |
| 0,92 | 12,5 | 15,5% | 15,5% | 53,2% | 51,2% |
| 0,95 | 20 | 11,0% | 11,0% | 49,5% | 47,4% |
| 0,97 | 33 | 7,1% | 8,6% | 44,1% | 29,4% |
| 0,98 | 50 | 4,0% | 5,9% | 41,2% | 20,9% |
| 0,99 | 100 | 1,0% | 2,6% | 36,5% | 12,1% |

Hasta ideas de 20 años casi no cambia nada. Con más persistencia la industria pierde mucho menos con el costo fijo de BKS, pero igual no baja del 10% con γ = 0,99. Servicios cambia menos de dos puntos en todos los casos. Los datos están en `resultados/persistencia_kappa468/punto1_completa.csv`.

*Cómo se corrió.* Con la grilla completa el equilibrio de γ = 0,85 con ϕ = 0,10 no convergió en casi tres horas, y como `punto1.m` guarda todo recién al final, la corrida se cortó. Los equilibrios de γ entre 0,895 y 0,99 se volvieron a resolver arrancando de los precios que ya había encontrado, con un error máximo de 7e-5. Para γ = 0,75 y 0,85 solo hay grilla chica (`resultados_prueba/persistencia_kappa468_chica/`), donde las pérdidas difieren en menos de tres puntos de las de κ_M = 6,47.

**3.6. Overleaf.** Sección de Argentina (dato, ϕ, pérdidas, transición) y tabla y gráfico del punto 1. Correcciones pendientes: mencionar que la elección de ocupación tiene un shock logit chico (`xi` en `parametros.m`, 5% del salario) que BKS no tienen, y cambiar "con ϕ = 0 no hay equilibrio" por "numéricamente inestable".

**3.7. La persistencia argentina.** Calibrar un γ para Argentina con la tasa de cierre de empresas y, con ese γ, repetir 3.3 y 3.4.

*El dato.* La OEDE (Observatorio de Empleo y Dinámica Empresarial, con datos del SIPA) publica las aperturas y cierres de empresas privadas empleadoras por provincia y sector (industria, comercio y servicios) para 1996–2016, junto con sus tasas, en el portal de datos abiertos del Ministerio de Producción (dataset "Indicadores de empresas privadas OEDE", archivos `empresas-provincial-letra-movilidad-anual.csv` y `empresas-provincial-letra-tasas-movilidad-anual.csv`; leídos el 14/12/2026, la página de la OEDE estaba caída). Sumando las provincias queda `datos/cierre_empresas_oede.csv`, con aperturas, cierres, el denominador de la tasa (cierres / tasa) y las tasas, por sector y para el total de los tres. La tabla tiene la tasa anual de cierre, promedio por período.

| Período | Total | Industria | Comercio | Servicios |
|---|---|---|---|---|
| 1996–2000 | 16,8% | 14,2% | 20,5% | 15,8% |
| 2003–2016 | 13,3% | 9,2% | 14,8% | 13,5% |
| 2007–2016 | 14,1% | 9,7% | 15,7% | 14,2% |
| 1996–2016 | **14,6%** | 11,0% | 16,8% | 14,3% |

BKS calibran γ a una tasa de cierre de 10% (EE.UU.). En Argentina es más alta en todos los períodos, entre 13% y 17% para el total. Coincide con el 14,7% promedio 2007–2019 que informó el gobierno en 2026. Hay que tener en cuenta que una empresa "cierra" en el SIPA cuando deja de declarar empleados, lo que incluye las que pasan a la informalidad, así que la tasa puede sobrestimar los cierres reales. Y la industria cierra bastante menos que comercio y servicios, pero el modelo tiene un solo γ.

*De la tasa de cierre a γ.* En el modelo la tasa de cierre no es 1 − γ sino (1 − γ) × f, con f = [N_S(1 − N_S) + N_M(1 − N_M)] / (N_S + N_M) y N_S, N_M las fracciones de empresarios de cada sector (`lado_produccion.m`; `calibracion.m` lo usa para el 10% de EE.UU.). Con ϕ = 1, f = 0,955; con el ϕ argentino, f = 0,944 (N_S = 5,9%, N_M = 0,3%, grilla completa). La tabla muestra el γ que sale de cada tasa.

| Tasa de cierre | γ argentino | Años que dura una idea |
|---|---|---|
| 14,6% (1996–2016) | **0,845** | 6,5 |
| 16,8% (1996–2000) | 0,822 | 5,6 |
| 14,1% (2007–2016) | 0,851 | 6,7 |

Contra 0,895 (9,5 años) de EE.UU. En el punto 1, con γ = 0,85 y ϕ = 0,10 servicios pierde 23,5% de PTF (18,8% con el γ de EE.UU.) e industria 56,3% (54,9%).

*Correr con el γ argentino.* `correr_argentina.m` tiene la opción `gamma`, que resuelve ϕ = 1 y calibra el ϕ argentino con ese γ (resultados en `argentina_<grilla>_gamma<valor>/`). Con otro γ la curva de financiamiento externo se mueve, así que el ϕ argentino se recalibra.

*Resultado (3.3 con γ = 0,845), grilla completa.* El ϕ argentino casi no cambia y queda en **0,083** (0,082 con el γ de EE.UU.), con un financiamiento externo de 0,280. La pérdida, en cambio, es mayor, sobre todo en servicios.

| Pérdida contra ϕ = 1 | γ de EE.UU. (0,895) | γ argentino (0,845) |
|---|---|---|
| PIB | −49,8% | −54,3% |
| PTF agregada | −29,8% | −33,7% |
| PTF servicios | −19,1% | −24,3% |
| PTF industria | −55,6% | −57,0% |

Es lo que dice el punto 1. Con menos persistencia el autofinanciamiento alcanza para menos, y eso pega sobre todo en servicios, porque en industria la pérdida ya está cerca de su máximo. Con ϕ = 1 el γ casi no cambia la PTF (1,559 con γ = 0,845 y 1,560 con 0,895), porque sin fricción la asignación es eficiente con cualquier persistencia. Por eso, para la PTF, el benchmark de 3.8 da casi lo mismo, sea EE.UU. con ϕ = 1 o Argentina con ϕ = 1. Como chequeo, con γ = 0,845 y el ϕ argentino la tasa de cierre del modelo da 14,4%, contra 14,6% en los datos. La grilla chica da casi lo mismo, con diferencias de menos de un punto (−54,8%, −33,8%, −24,5% y −57,1%). Los resultados están en `resultados/argentina_completa_gamma0.845/`, y los de la grilla chica en `resultados_prueba/argentina_chica_gamma0.845/`.

*Cómo se corrió la grilla completa.* Arrancando desde los precios de siempre (`guess = [-0.043 0.643 0.726]`), la barrida quedó trabada más de una hora en ϕ = 0,10. Hubo que relanzarla con `guess = [-0.0416 0.6062 0.7400]`, que son los precios de ϕ = 0,10 con γ = 0,845 en la grilla chica, y con `phis = 0.10:-0.01:0.07`. Aun así ϕ = 0,10 no convergió del todo (error 2,8e-4) y quedó afuera de la interpolación, que usó 0,08 y 0,09. Tardó casi dos horas.

*Resultado (3.4 con γ = 0,845), preliminar.* La transición de ϕ = 0,083 a ϕ = 0,5 con la grilla chica (`correr_transicion.m` con `phi_ini = 0.083`, `phi_fin = 0.5` y `gammas = 0.845`) no llegó a la tolerancia. El camino de precios quedó en un ciclo, con un error que oscila entre 5,8e-3 y 8,5e-3 durante más de cien iteraciones, y con una corrección más suave (`amort = 0.2`) el ciclo fue el mismo. Los números salen de la iteración con menor error (6,1e-3, en el mercado de trabajo del año 3). En los demás años y mercados el error queda debajo de 0,35%.

| | γ de EE.UU. | γ argentino |
|---|---|---|
| Ganancia de PTF de largo plazo | +26% | +30% |
| Ganancia de PTF servicios / industria | +13% / +83% | +17% / +83% |
| Ganancia de PIB | +65% | +70% |
| Camino de la PTF hecho en el año del shock | 84% | 89% |
| Mitad del camino del capital | 10,4 años | 9,5 años |
| Brecha con ϕ = 1 recuperada | 62% | 58% |

La historia es la misma que con el γ de EE.UU., un poco más marcada. La PTF se pasa de largo, con el máximo en el año 4, y la tasa salta de −4,3% a −0,4% y llega a 0,9% en el año 4. Con menos persistencia la mejora rinde algo más y el capital llega algo más rápido, como en Moll. Los caminos de la mejor iteración están en `resultados_prueba/transicion_argentina_gamma0.845_chica/preliminar/`.

**3.8. El planteo.** La persistencia es un parámetro, no una política: no hablar de "mejorar la persistencia". Sí se puede argumentar que la inestabilidad macro argentina es consistente con una persistencia baja de la productividad, y que por eso la misma fricción financiera le cuesta más a la Argentina. Además, definir el benchmark contra el que se mide la pérdida argentina: EE.UU. (la calibración de BKS con ϕ = 1) o Argentina con crédito perfecto (su γ con ϕ = 1).

Tiempos aproximados con grilla chica: 3.2 y 3.3 menos de 3 minutos (32 con la completa), 3.4 entre 30 y 60 minutos, 3.5 unos 30 minutos.

### Comentarios del profesor a tener en cuenta (para todos)

- **El eje del trabajo** es la interacción entre persistencia y sector, a la Moll: la industria necesita más escala, así que la persistencia debería importarle más, en el estado estacionario y en la transición. Ya aparece en los puntos 1 y 2 y en la descomposición.
- **Al mover γ con todo lo demás fijo, también cambia la distribución de tamaños.** Hay que decirlo explícitamente en el informe (o recalibrar, si da el tiempo).
- **La caída de activos** (tipo corralito 2001) queda como extensión secundaria: habría que definir si la caída es pareja para todos o no, porque el resultado depende de eso.

## Referencias

- Buera, F. J., Kaboski, J. P. y Shin, Y. (2011). Finance and Development: A Tale of Two Sectors. *American Economic Review*, 101(5), 1964–2002.
- Moll, B. (2014). Productivity Losses from Financial Frictions: Can Self-Financing Undo Capital Misallocation? *American Economic Review*, 104(10), 3186–3221.
- Buera, F. J. y Shin, Y. (2013). Financial Frictions and the Persistence of History: A Quantitative Exploration. *Journal of Political Economy*, 121(2), 221–272.
- Beck, T., Demirgüç-Kunt, A. y Levine, R. (2000). A New Database on the Structure and Development of the Financial Sector. *World Bank Economic Review*, 14(3), 597–605.
