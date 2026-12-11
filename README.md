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
├── modelo_base/            el modelo de BKS (funciones)
└── correr_modelo_base.m    paso 1: corre el modelo base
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

## Referencias

- Buera, F. J., Kaboski, J. P. y Shin, Y. (2011). Finance and Development: A Tale of Two Sectors. *American Economic Review*, 101(5), 1964–2002.
- Moll, B. (2014). Productivity Losses from Financial Frictions: Can Self-Financing Undo Capital Misallocation? *American Economic Review*, 104(10), 3186–3221.
- Buera, F. J. y Shin, Y. (2013). Financial Frictions and the Persistence of History: A Quantitative Exploration. *Journal of Political Economy*, 121(2), 221–272.
