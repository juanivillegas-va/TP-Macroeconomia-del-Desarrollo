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

**Pendiente: los quiebres.** Las curvas tienen un quiebre cerca del año 27 (γ = 0,895) y del 34 (γ = 0,92), en los dos sectores a la vez. **No son de la grilla**: están en los mismos años con la chica y con la intermedia. Coinciden con el momento en que la tasa de interés toca su mínimo (cerca de −4,9%, igual en los dos casos) y empieza a subir. Probablemente algún grupo cambia de comportamiento a ese nivel de tasa. Hay que entenderlo para el informe, porque afecta la vida media de servicios con γ = 0,92 (por eso cambia de 25 a 29 años entre grillas).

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

## Lo que falta

### Punto 2 (Sebastián)

- [x] Programar la transición y probarla (se queda quieta; reproduce los números de la versión anterior).
- [x] Correr los tres γ con grilla chica y con grilla intermedia.
- [x] Descomposición capital contra selección en la transición.
- [ ] Entender los quiebres de las curvas (mínimo de la tasa de interés).
- [ ] Chequeo de horizonte: T = 150 contra T = 125.
- [ ] Escribir la sección de dinámica y resultados en el Overleaf, con los números de la grilla intermedia y la descomposición.

### Punto 3: Argentina (Tomás)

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

Resultados: con grilla chica en `resultados_prueba/argentina_chica/`, con las otras en `resultados/argentina_<grilla>/`. Guarda la tabla (`argentina_tabla.csv`), la curva (`argentina_curva.csv`: ratio, precios y PTF de cada ϕ), todo junto en `argentina.mat` y el gráfico de la curva con el dato (`argentina_curva.png`). Las funciones están en `argentina/`: `resolver_phi.m` (un equilibrio y sus medidas), `calibrar_phi.m`, `tabla_argentina.m` y `grafico_argentina.m`.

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

**3.5. Robustez del punto 1.** Repetir `correr_persistencia.m` con el κ_M de BKS (4,68) en vez del nuestro (6,47), dejando todo lo demás fijo (en `parametros.m`, o en `punto1.m` después de `prm0 = parametros();`). Es un chequeo de sensibilidad, no una calibración nueva: con 4,68 la industria ya no tiene 47 empleados por establecimiento. La pregunta es si "la industria no baja del 10% de pérdida ni con γ = 0,99" depende de ese valor. Guardar en otra carpeta (opción `salida`) para no pisar los resultados.

**3.6. Overleaf.** Sección de Argentina (dato, ϕ, pérdidas, transición) y tabla y gráfico del punto 1. Correcciones pendientes: mencionar que la elección de ocupación tiene un shock logit chico (`xi` en `parametros.m`, 5% del salario) que BKS no tienen, y cambiar "con ϕ = 0 no hay equilibrio" por "numéricamente inestable".

**3.7. La persistencia argentina.** Calibrar un γ para Argentina con la tasa de salida de firmas (SIPA u OEDE, el Observatorio de Empleo y Dinámica Empresarial): la duración esperada de una idea es 1/(1 − γ), así que γ = 1 − tasa de salida anual. Con ese γ y el ϕ argentino, repetir 3.3 y 3.4.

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
