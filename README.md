# 🧠 NeuraPeak - Medición & Optimización Cognitiva (IQ)

<p center="align">
  <img src="assets/icon/app_icon.jpg" alt="NeuraPeak App Logo" width="160" style="border-radius: 24px;" />
</p>

**NeuraPeak** es una aplicación móvil nativa desarrollada en **Flutter** orientada a medir, evaluar y optimizar el Coeficiente Intelectual (IQ) y las funciones ejecutivas del cerebro mediante una arquitectura **100% Offline-First** con persistencia local en **SQLite**.

---

## 🚀 Características Principales

### 1. 🧪 Motor de Cálculo de IQ (WAIS / Matrices Progresivas de Raven)
- **20 Preguntas de Matrices Visuales 100% Únicas**: Evaluaciones de razonamiento fluido, rotación angular (45°), adición/cancelación lógica XOR, secuencias poligonales y simetría.
- **Ajuste Psicométrico por Edad**: Cálculo basado en la fórmula de Puntaje Z estandarizado ($\mu = 100$, $\sigma = 15$) adaptado a cohortes de edad (<20, 20-29, 30-39, 40-49, 50-59, 60+):
  $$Z = \frac{\text{RawScore} - \mu_{\text{edad}}}{\sigma_{\text{edad}}}$$
  $$\text{IQ} = \max\left(70, \min\left(160, 100 + Z \times 15\right)\right)$$

### 2. 💾 Persistencia de Datos Estricta 100% Offline (SQLite)
- **Sin Dependencias Nube**: Máxima privacidad de datos sin llamadas a APIs externas.
- **Base de Datos Local (`neurapeak.db`)**: Sistema de control de versiones y migraciones automáticas (`schema_migrations`).
- Guardado completo de perfiles de usuario, historial de evaluaciones y logs de actividad.

### 3. 🌗 Modos Claro y Oscuro (Light & Dark Theme)
- Diseño **Health-Tech Minimalista** accesible con conmutador instantáneo en la barra superior (☀️/🌙).
- Paletas de colores con contraste optimizado en ambas modalidades para prevenir la fatiga visual.

### 4. 📊 Dashboard Principal & Ruta de Mejora
- **Métrica Principal**: Muestra destacada del IQ Actual y variación respecto al test inicial ($\Delta\text{IQ}$).
- **Indicadores Secundarios**: Racha de días activos, nivel de plasticidad cerebral y gráfico de línea de evolución temporal (`fl_chart`).
- **Sección "Ruta de Mejora"**: Tarjetas de entrenamiento recomendadas dinámicamente según las debilidades cognitivas detectadas.

### 5. 🧩 Módulos de Entrenamiento Cognitivo & Físico
- **Entrenamiento Mental**:
  - 🧠 *Dual N-Back*: Potenciación de la memoria de trabajo prefrontal (N=1, N=2, N=3).
  - 🎨 *Stroop Test*: Flexibilidad mental y control de respuesta inhibitoria.
  - ⚡ *Secuencias Lógicas*: Velocidad de procesamiento de patrones numéricos.
- **Entrenamiento Físico & Hábitos**:
  - 🏃 *Cardio Aeróbico BDNF*: Temporizador de intervalos HIIT (30s esfuerzo / 15s descanso) para estimular la neurogénesis y la síntesis de BDNF.
  - 🌬️ *Respiración Box 4-4-4-4*: Guía visual de enfoque profundo (Deep Work) y reducción del cortisol con retroalimentación háptica.

### 6. 🔄 Módulo de Re-evaluación Anti-Memorización
- Generación de tests dinámicos con semillas estocásticas para evitar el efecto memoria o aprendizaje en evaluaciones posteriores.

---

## 🗂️ Arquitectura de Software

La aplicación sigue una arquitectura limpia desacoplada por capas:

```
lib/
├── main.dart                   # Punto de entrada de la aplicación
├── core/
│   ├── theme/                  # AppTheme (Dark & Light Mode)
│   └── utils/                  # HapticsHelper (Vibraciones y hápticos)
├── data/
│   ├── database/               # DBHelper (SQLite & Migraciones)
│   ├── models/                 # UserModel, IQResultModel, ActivityModel
│   └── repositories/           # UserRepository, IQRepository, ActivityRepository
├── logic/
│   ├── iq_engine.dart          # Algoritmo Psicométrico de Z-Score por Edad
│   ├── matrix_generator.dart   # Generador de Matrices Visuales 3x3
│   ├── recommendation_engine.dart # Motor de la Ruta de Mejora
│   └── app_provider.dart       # Estado reactivo global (ChangeNotifier)
└── presentation/
    ├── screens/                # Onboarding, IQTest, Dashboard, Exercises, Reeval
    └── widgets/                # MatrixCellWidget, CustomPainter, DualNBack, Stroop, HIIT...
```

---

## 🗄️ Esquema de Base de Datos (SQLite)

```sql
CREATE TABLE schema_migrations (
  version INTEGER PRIMARY KEY,
  applied_at TEXT NOT NULL
);

CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  age INTEGER NOT NULL,
  gender TEXT CHECK(gender IN ('M', 'F', 'OTHER')) NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE iq_test_results (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  score_raw INTEGER NOT NULL,
  iq_score INTEGER NOT NULL,
  time_taken_seconds INTEGER NOT NULL,
  tested_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE activity_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  activity_type TEXT CHECK(activity_type IN ('MENTAL', 'PHYSICAL')) NOT NULL,
  activity_name TEXT NOT NULL,
  duration_minutes INTEGER NOT NULL,
  completed_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

---

## 🔧 Requisitos e Instalación

### Prerrequisitos
- **Flutter SDK**: `>= 3.10.4`
- **Dart SDK**: `>= 3.10.4`

### Pasos de Configuración

1. **Clonar el repositorio**:
   ```bash
   git clone https://github.com/tu-usuario/neurapeak.git
   cd neurapeak
   ```

2. **Instalar dependencias**:
   ```bash
   flutter pub get
   ```

3. **Ejecutar Pruebas Unitarias**:
   ```bash
   flutter test
   ```

4. **Ejecutar la aplicación**:
   ```bash
   flutter run
   ```

---

## 🛠️ Tecnologías Utilizadas

- **Lenguaje**: Dart
- **Framework**: Flutter
- **Base de Datos**: SQLite (`sqflite` & `sqflite_common_ffi`)
- **Manejo de Estado**: Provider
- **Gráficos**: `fl_chart`
- **Tipografía**: `google_fonts` (Outfit, Space Grotesk)
- **Generador de Iconos**: `flutter_launcher_icons`

---

## 📄 Licencia

Este proyecto está bajo la Licencia **MIT**. Consulta el archivo `LICENSE` para más información.
