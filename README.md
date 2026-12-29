# Customer Intelligence & Loyalty Analytics — Fashion Retail

Análisis completo (SQL · Python · Power BI) de una marca de moda premium con tiendas en España:
rendimiento de la red frente a objetivos y frente al año anterior, segmentación RFM (Recencia, Frecuencia y Valor Monetario) de clientes y detección de clientes en riesgo de abandono.

Diseñado a partir de mi experiencia de 10 años como Area Manager en retail de moda: las preguntas de negocio son las que me hacía cada semana al revisar mis tiendas.

> 🚧 **Proyecto en desarrollo.** Este README se actualiza en cada fase.

---

## 📌 El problema de negocio

Una marca de moda premium con 8 puntos de venta en España (5 tiendas físicas consolidadas,
2 aperturas recientes y canal online) ve que sus ventas se mantienen, pero la dirección comercial
no tiene una visión clara de qué tiendas están cumpliendo objetivos, cuáles crecen respecto al año anterior y si sus clientes repiten o se pierden.

Este proyecto responde a esa necesidad: analiza el rendimiento de cada tienda frente a objetivo y
frente al año anterior (like-for-like), identifica qué categorías funcionan en cada punto de venta y segmenta a los clientes (RFM) para detectar a los más valiosos y a los que están en riesgo de abandono. El objetivo es que dirección pueda decidir dónde actuar: en qué tiendas, con qué producto y sobre qué clientes.

---

## ❓ Preguntas de negocio

### Bloque 1 — Overview de la red de tiendas
*Para: dirección comercial y Area Managers*

1. ¿Cómo evoluciona el revenue mensual vs el año anterior (LY)?
2. ¿Qué tiendas cumplen su objetivo mensual y cuáles se quedan lejos?
3. ¿Cuál es el % de cumplimiento acumulado del año por tienda, y cuánto le falta a cada una para su objetivo anual?
4. ¿Qué tienda tiene mejor y peor resultado del año, en % vs objetivo y en % vs LY (like-for-like)?
5. ¿Cuáles son las ventas por m² de cada tienda física?
6. ¿Cuál es el ticket medio por canal y por ciudad?
7. ¿Qué categorías se venden más y menos en las tiendas de mayor y menor revenue? ¿Influyen el tipo de tienda y la ciudad?
8. ¿Qué categorías y tiendas tienen más devoluciones, y por qué motivo?

### Bloque 2 — Customer 360 & Fidelización
*Para: CRM y marketing*

1. ¿Qué segmento RFM genera más valor?
2. ¿Cuántos clientes están en riesgo de abandono?
3. ¿Qué clientes deberían subir de tier (nivel)?
4. ¿Cuál es la frecuencia media de compra por loyalty tier?
5. ¿Qué canal de adquisición produce clientes más valiosos?

---

## 🧭 Decisiones de diseño

### Red de tiendas

| Grupo | Tiendas | Datos | Comparativa vs LY (LFL) | Ventas por m² |
|---|---|---|---|---|
| Físicas consolidadas | 5 | 2 años | ✅ | ✅ |
| Online | 1 | 2 años | ✅ | ❌ (sin m²) |
| Físicas nuevas | 2 | Último año | ❌ | ✅ |
| **Total** | **8** | | **6 tiendas** | **7 tiendas** |

Las 2 aperturas recientes se excluyen de la comparativa vs año anterior porque no tienen año previo (criterio *like-for-like*), pero sí se incluyen en el análisis por producto y por cliente.

### Modelo de datos

Base de datos relacional en MySQL con 7 tablas: `stores`, `store_targets`, `customers`, `products`, `transactions`, `transaction_items` y `returns` ([DDL](sql/01_DDL_fashion_retail_ci.sql)).

- **Objetivos por tienda y mes** (`store_targets`), en euros y en unidades (orientativas). Un único objetivo por tienda y mes.
- **El histórico de ventas no se borra nunca**: las claves foráneas de ventas y devoluciones usan `ON DELETE RESTRICT`.
- **Los datos derivados no se guardan**: la edad del cliente o los días entre compra y devolución se calculan en las consultas.

### Fuentes de datos

Combinación de CSV públicos (`data/raw/`) y datos simulados con Python (Faker) para completar lo que las fuentes públicas no cubren.

---

## 🛠️ Herramientas

| Fase | Herramienta |
|---|---|
| Base de datos | MySQL |
| Limpieza, simulación y análisis | Python (pandas, numpy, Faker) |
| Visualización exploratoria | matplotlib, seaborn |
| Dashboards | Power BI |
| Control de versiones | Git y GitHub |

---

## 🗺️ Fases del proyecto

- [x] **Fase 1** — Diseño de la base de datos (DDL)
- [ ] **Fase 2** — Datos: revisión de los CSV, simulación y carga en MySQL
- [ ] **Fase 3** — Análisis exploratorio con SQL por bloques
- [ ] **Fase 4** — Segmentación RFM y KPIs (Python + SQL)
- [ ] **Fase 5** — Dashboards en Power BI
- [ ] **Fase 6** — Conclusiones y recomendaciones de negocio

---

## 📁 Estructura del repositorio

```
├── data/
│   ├── raw/          # CSV originales, sin modificar
│   └── processed/    # CSV limpios y datos simulados
├── sql/              # DDL, inserciones y consultas
├── notebooks/        # Exploración, simulación, carga y RFM
├── dashboards/       # Archivos de Power BI
├── images/           # Diagrama ERD y capturas
├── requirements.txt
└── README.md
```

---

## ⚠️ Limitaciones y próximos pasos

- **Stock:** el modelo no incluye inventario, por lo que no se puede analizar si las ventas por categoría dependen de la disponibilidad de producto en tienda.
- **Campañas de CRM:** fuera del alcance actual. Como siguiente fase se plantea analizar conversión y ROI por campaña, el canal CRM más eficaz por segmento y la respuesta de los clientes VIP.
- **Automatización de la carga diaria:** en un entorno real, las ventas, devoluciones y clientes se actualizan cada día. Como mejora se plantea un proceso automático (ETL) que cargue cada día solo los datos nuevos en MySQL (carga incremental) y una actualización programada de los dashboards de Power BI, para que dirección vea siempre los datos del día anterior.

---

## 👩‍💼 Autora

**Ingrid Espinel** — Data & Business Analyst con experiencia en retail de moda.
