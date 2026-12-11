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
├── correr_modelo_base.m     paso 1: corre el modelo base
└── correr_persistencia.m    paso 2: mueve la persistencia
```

El código corre en MATLAB y en Octave, sin toolboxes. Todo se corre desde la carpeta `matlab/`.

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

BKS, con ϕ = 0, obtienen −36% de PTF agregada, −26% en servicios y −55% en industria. Usamos ϕ = 0,10 porque con ϕ = 0 el modelo no tiene equilibrio: los empleados ahorran pero no le pueden prestar a nadie, y la tasa de interés cae hasta −δ.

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

## Lo que falta (Tomás y Sebastián)

### Punto 2: dinámica

Hay que calcular la transición después de un shock sorpresivo y permanente a ϕ, con previsión perfecta, como en Buera y Shin (2013, apéndice B.2):

1. Resolver los dos estados estacionarios, el inicial y el final, con `equilibrio.m`. El final da el valor v_T.
2. Proponer caminos de precios (r_t, w_t, p_S,t) para t = 0, …, T, con T de 100 a 200 años.
3. Hacia atrás, de t = T−1 a 0: con los precios de cada año armar `tablas.m` y dar un paso de Bellman con `mejora.m`, usando v_{t+1}. Así salen las políticas de ahorro de cada año.
4. Hacia adelante, desde la distribución del estado estacionario inicial: aplicar un paso de la ley de movimiento por año. `distribucion.m` itera hasta la distribución estacionaria; para la transición hay que usar un solo paso (la misma matriz, aplicada una vez).
5. Con `agregados.m` calcular los excesos de demanda de cada año, corregir los precios y volver al paso 3 hasta que todos los mercados se vacíen todos los años.

Ojo: corregir los precios año por año converge lento. Conviene actualizar todo el camino de precios junto, con un método cuasi-Newton (Broyden).

La velocidad se mide como en Moll (2014): los años que tarda la PTF de cada sector en hacer la mitad del camino al nuevo estado estacionario.

Para chequear: con una versión anterior del código, un corte de crédito de ϕ = 1 a ϕ = 0,10 da que servicios se ajusta casi enseguida y que la PTF de la industria tarda 12 años en hacer la mitad del ajuste con γ = 0,895, 17 años con γ = 0,92 y 26 años con γ = 0,95.

### Punto 3: Argentina

El ϕ argentino es el que hace que el financiamiento externo sobre PIB del modelo (`medidas.m` lo calcula como `ExtFin_GDP`) iguale al dato. Para Argentina, el dato de BKS es 0,28 en 1991–2000. Se puede buscar con `fzero` sobre ϕ, resolviendo un equilibrio en cada evaluación.

Ojo: con ϕ = 0,10 el modelo da 0,34, así que el ϕ argentino queda un poco por debajo de 0,10. Cerca de ϕ = 0 el equilibrio se vuelve difícil de encontrar: la tasa de interés se acerca a −δ.

Después, con el código del punto 2, se puede simular una mejora del crédito desde el ϕ argentino y ver cuánto tarda cada sector en ajustarse.

## Referencias

- Buera, F. J., Kaboski, J. P. y Shin, Y. (2011). Finance and Development: A Tale of Two Sectors. *American Economic Review*, 101(5), 1964–2002.
- Moll, B. (2014). Productivity Losses from Financial Frictions: Can Self-Financing Undo Capital Misallocation? *American Economic Review*, 104(10), 3186–3221.
- Buera, F. J. y Shin, Y. (2013). Financial Frictions and the Persistence of History: A Quantitative Exploration. *Journal of Political Economy*, 121(2), 221–272.
