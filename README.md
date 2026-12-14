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

Tiempos aproximados con grilla chica: 3.2 unos 15 minutos, 3.4 entre 30 y 60 minutos, 3.5 unos 30 minutos.

### Comentarios del profesor a tener en cuenta (para todos)

- **El eje del trabajo** es la interacción entre persistencia y sector, a la Moll: la industria necesita más escala, así que la persistencia debería importarle más, en el estado estacionario y en la transición. Ya aparece en los puntos 1 y 2 y en la descomposición.
- **Al mover γ con todo lo demás fijo, también cambia la distribución de tamaños.** Hay que decirlo explícitamente en el informe (o recalibrar, si da el tiempo).
- **La caída de activos** (tipo corralito 2001) queda como extensión secundaria: habría que definir si la caída es pareja para todos o no, porque el resultado depende de eso.

## Referencias

- Buera, F. J., Kaboski, J. P. y Shin, Y. (2011). Finance and Development: A Tale of Two Sectors. *American Economic Review*, 101(5), 1964–2002.
- Moll, B. (2014). Productivity Losses from Financial Frictions: Can Self-Financing Undo Capital Misallocation? *American Economic Review*, 104(10), 3186–3221.
- Buera, F. J. y Shin, Y. (2013). Financial Frictions and the Persistence of History: A Quantitative Exploration. *Journal of Political Economy*, 121(2), 221–272.
- Beck, T., Demirgüç-Kunt, A. y Levine, R. (2000). A New Database on the Structure and Development of the Financial Sector. *World Bank Economic Review*, 14(3), 597–605.
