# ==============================================================================
# MASTER EN MATEMATICAS PARA LOS INSTRUMENTOS FINANCIEROS
# SERIES TEMPORALES - PRACTICA 1
# Jordi Ávila López
# Metodologia Box-Jenkins: Identificacion, Estimacion, Diagnosis y Prediccion
# ==============================================================================


# ==============================================================================
# 0. CARGA Y PREPARACION DE DATOS
# ==============================================================================
# Leemos el archivo Excel (hoja "Full1", columnas X1 a X5).
# Si no tienes el paquete instalado, ejecuta una sola vez: install.packages("readxl")
library(readxl)
datos <- read_excel("data/MMIF_ST_2627_practica1.xlsx")

# Como las 5 series tienen distinta longitud, Excel rellena el final de las mas
# cortas con NA. Usamos na.omit() para quedarnos con las observaciones reales y
# ts() para convertir cada vector en un objeto de serie temporal (frecuencia = 1).
X1 <- ts(na.omit(datos$X1))   # n = 400
X2 <- ts(na.omit(datos$X2))   # n = 400
X3 <- ts(na.omit(datos$X3))   # n = 200
X4 <- ts(na.omit(datos$X4))   # n = 300
X5 <- ts(na.omit(datos$X5))   # n = 200


# ==============================================================================
# SERIE X1 (n = 400) -> Modelo seleccionado: AR(1)
# ==============================================================================

### 1. Identificacion (inspeccion visual, ACF y PACF)
# Observamos si la serie oscila en torno a una media y varianza constantes.
par(mfrow = c(1, 1))
plot.ts(X1, col = 4, main = "Serie X1", ylab = "X1")

# La ACF decae exponencialmente alternando signo y la PACF se corta bruscamente
# tras el retardo 1 (valor negativo) -> patron clasico de un AR(1) estacionario.
par(mfrow = c(2, 1))
acf(X1, ylim = c(-1, 1), main = "ACF X1")
pacf(X1, ylim = c(-1, 1), main = "PACF X1")

### 2. Estimacion y diagnosis de residuos
# Ajustamos un ARIMA(1,0,0) = AR(1) por maxima verosimilitud.
fit1 <- arima(X1, c(1, 0, 0))
fit1

# Comparamos visualmente la serie original (negro) con los residuos (rojo).
par(mfrow = c(1, 1))
ts.plot(X1, fit1$residuals, col = c(1, 2), main = "X1 vs Residuos AR(1)")

# Diagnosis: verificamos si los residuos se comportan como ruido blanco
# (todas las barras de ACF y PACF deben caer dentro de las bandas +-1.96/sqrt(n)).
par(mfrow = c(2, 1))
acf(fit1$residuals, ylim = c(-1, 1), main = "ACF Residuos X1")
pacf(fit1$residuals, ylim = c(-1, 1), main = "PACF Residuos X1")

### 3. Evaluacion predictiva ex-post (ultimas 12 observaciones: t = 389..400)
# Reservamos las ultimas 12 observaciones como conjunto de test y reestimamos
# el modelo usando exclusivamente las primeras 388 observaciones.
X1_train    <- X1[1:388]
fit1_expost <- arima(X1_train, c(1, 0, 0))
pred1       <- predict(fit1_expost, n.ahead = 12)

# Intervalo de confianza aproximado al 95%: prediccion +- 2 * error estandar.
inf1 <- pred1$pred - 2 * pred1$se
sup1 <- pred1$pred + 2 * pred1$se
minx <- min(X1, inf1)
maxx <- max(X1, sup1)

# Grafico completo de serie real (azul) vs prediccion ex-post (rojo) y bandas.
par(mfrow = c(1, 1))
ts.plot(X1, pred1$pred, col = c(4, 2), ylim = c(minx, maxx),
        main = "Prediccion ex-post X1 (AR(1))", ylab = "X1")
lines(inf1, col = "blue", lty = "dashed")
lines(sup1, col = "blue", lty = "dashed")

# Calculo de errores de prediccion y metricas de precision (EQM, REQM, EAM, EPAM).
errors1 <- X1[389:400] - pred1$pred
ts.plot(errors1, col = 2, main = "Errores ex-post X1")
abline(h = 0, lty = "dashed")

eqm1  <- sum(errors1 * errors1) / 12
reqm1 <- eqm1^(0.5)
eam1  <- sum(abs(errors1)) / 12
epam1 <- sum(abs(errors1 / X1[389:400])) / 12
eqm1; reqm1; eam1; epam1

### 4. Prediccion ex-ante (24 periodos futuros: t = 401..424)
# Usamos el modelo estimado con toda la muestra (fit1). Al ser un AR(1) causal,
# la prediccion puntual revierte rapidamente hacia la media de la serie.
pred1_fut <- predict(fit1, n.ahead = 24)
inf1_fut  <- pred1_fut$pred - 2 * pred1_fut$se
sup1_fut  <- pred1_fut$pred + 2 * pred1_fut$se

par(mfrow = c(1, 1))
ts.plot(X1, pred1_fut$pred, col = c(4, 2),
        ylim = range(X1, inf1_fut, sup1_fut),
        main = "Prediccion ex-ante X1 (24 periodos)", ylab = "X1")
lines(inf1_fut, col = "blue", lty = "dashed")
lines(sup1_fut, col = "blue", lty = "dashed")

### 5. Exportacion de figura compuesta (2x3) para el informe LaTeX
# graphics.off() evita conflictos con dispositivos abiertos previamente.
graphics.off()
png("figures/fig_X1_completa.png", width = 1600, height = 900, res = 120)
par(mfrow = c(2, 3), mar = c(4, 4, 3.8, 1.5), cex.main = 1.05)

# Fila 1: Identificacion de la serie estacionaria
plot.ts(X1, col = 4, main = "Serie X1", ylab = "X1")
acf(X1, ylim = c(-1, 1), main = "ACF X1")
pacf(X1, ylim = c(-1, 1), main = "PACF X1")

# Fila 2: Diagnosis de residuos y prediccion ex-post con zoom en t = 350..400
acf(fit1$residuals, ylim = c(-1, 1), main = "ACF Residuos AR(1)")
pacf(fit1$residuals, ylim = c(-1, 1), main = "PACF Residuos AR(1)")

ylim_zoom1 <- range(X1[350:400], inf1, sup1)
ts.plot(X1, pred1$pred, col = c(4, 2), xlim = c(350, 400), ylim = ylim_zoom1,
        main = "Prediccion ex-post X1 (zoom)", ylab = "X1")
lines(inf1, col = "blue", lty = "dashed")
lines(sup1, col = "blue", lty = "dashed")

dev.off()
par(mfrow = c(1, 1))


# ==============================================================================
# SERIE X2 (n = 400) -> Modelo seleccionado: ARIMA(0,1,1)
# ==============================================================================

### 1. Identificacion y transformacion a estacionariedad
# X2 presenta tendencia estocastica / nivel no constante y su ACF decae de forma
# muy lenta y casi lineal -> evidencia de raiz unitaria (d = 1).
par(mfrow = c(1, 1))
plot.ts(X2, col = 4, main = "Serie X2", ylab = "X2")

par(mfrow = c(2, 1))
acf(X2, ylim = c(-1, 1), main = "ACF X2")
pacf(X2, ylim = c(-1, 1), main = "PACF X2")

# Aplicamos primera diferencia regular: dX2_t = X2_t - X2_{t-1}.
dX2 <- diff(X2)
par(mfrow = c(1, 1))
ts.plot(dX2, col = 4, main = "Primera diferencia: diff(X2)", ylab = "dX2")

# Sobre dX2: la ACF se corta bruscamente tras el retardo 1 y la PACF decae
# alternando signos -> modelo MA(1) sobre dX2, es decir, ARIMA(0,1,1) sobre X2.
par(mfrow = c(2, 1))
acf(dX2, ylim = c(-1, 1), main = "ACF diff(X2)")
pacf(dX2, ylim = c(-1, 1), main = "PACF diff(X2)")

### 2. Estimacion y diagnosis de residuos
fit2 <- arima(X2, c(0, 1, 1))
fit2

par(mfrow = c(1, 1))
ts.plot(X2, fit2$residuals, col = c(1, 2), main = "X2 vs Residuos ARIMA(0,1,1)")

# Comprobamos que los residuos no presentan autocorrelacion significativa.
par(mfrow = c(2, 1))
acf(fit2$residuals, ylim = c(-1, 1), main = "ACF Residuos X2")
pacf(fit2$residuals, ylim = c(-1, 1), main = "PACF Residuos X2")

### 3. Evaluacion predictiva ex-post (ultimas 12 observaciones: t = 389..400)
X2_train    <- X2[1:388]
fit2_expost <- arima(X2_train, c(0, 1, 1))
pred2       <- predict(fit2_expost, n.ahead = 12)

inf2 <- pred2$pred - 2 * pred2$se
sup2 <- pred2$pred + 2 * pred2$se
minx <- min(X2, inf2)
maxx <- max(X2, sup2)

# En un ARIMA(0,1,1) sin deriva, la prediccion puntual se estabiliza a partir
# del paso 2 y las bandas de confianza se ensanchan con el horizonte (raiz unitaria).
par(mfrow = c(1, 1))
ts.plot(X2, pred2$pred, col = c(4, 2), ylim = c(minx, maxx),
        main = "Prediccion ex-post X2 (ARIMA(0,1,1))", ylab = "X2")
lines(inf2, col = "blue", lty = "dashed")
lines(sup2, col = "blue", lty = "dashed")

errors2 <- X2[389:400] - pred2$pred
ts.plot(errors2, col = 2, main = "Errores ex-post X2")
abline(h = 0, lty = "dashed")

eqm2  <- sum(errors2 * errors2) / 12
reqm2 <- eqm2^(0.5)
eam2  <- sum(abs(errors2)) / 12
epam2 <- sum(abs(errors2 / X2[389:400])) / 12
eqm2; reqm2; eam2; epam2

### 4. Prediccion ex-ante (24 periodos futuros: t = 401..424)
pred2_fut <- predict(fit2, n.ahead = 24)
inf2_fut  <- pred2_fut$pred - 2 * pred2_fut$se
sup2_fut  <- pred2_fut$pred + 2 * pred2_fut$se

par(mfrow = c(1, 1))
ts.plot(X2, pred2_fut$pred, col = c(4, 2),
        ylim = range(X2, inf2_fut, sup2_fut),
        main = "Prediccion ex-ante X2 (24 periodos)", ylab = "X2")
lines(inf2_fut, col = "blue", lty = "dashed")
lines(sup2_fut, col = "blue", lty = "dashed")

### 5. Exportacion de figura compuesta 
graphics.off()
png("figures/fig_X2_completa.png", width = 1600, height = 900, res = 120)
par(mfrow = c(2, 3), mar = c(4, 4, 3.8, 1.5), cex.main = 1.05)

# Fila 1: Serie original en niveles y correlogramas de la primera diferencia
plot.ts(X2, col = 4, main = "Serie X2", ylab = "X2")
acf(dX2, ylim = c(-1, 1), main = "ACF diff(X2)")
pacf(dX2, ylim = c(-1, 1), main = "PACF diff(X2)")

# Fila 2: Diagnosis de residuos y prediccion ex-post con zoom en t = 350..400
acf(fit2$residuals, ylim = c(-1, 1), main = "ACF Residuos ARIMA(0,1,1)")
pacf(fit2$residuals, ylim = c(-1, 1), main = "PACF Residuos ARIMA(0,1,1)")

ylim_zoom2 <- range(X2[350:400], inf2, sup2)
ts.plot(X2, pred2$pred, col = c(4, 2), xlim = c(350, 400), ylim = ylim_zoom2,
        main = "Prediccion ex-post X2 (zoom)", ylab = "X2")
lines(inf2, col = "blue", lty = "dashed")
lines(sup2, col = "blue", lty = "dashed")

dev.off()
par(mfrow = c(1, 1))


# ==============================================================================
# SERIE X3 (n = 200) -> Modelo seleccionado: AR(1)
# ==============================================================================
### 1. Identificacion
# La serie oscila alrededor de una media constante. Su ACF decae exponencialmente
# y su PACF presenta un unico pico significativo en el retardo 1 -> AR(1).
par(mfrow = c(1, 1))
plot.ts(X3, col = 4, main = "Serie X3", ylab = "X3")

par(mfrow = c(2, 1))
acf(X3, ylim = c(-1, 1), main = "ACF X3")
pacf(X3, ylim = c(-1, 1), main = "PACF X3")

### 2. Estimacion y diagnosis de residuos
fit3 <- arima(X3, c(1, 0, 0))
fit3

par(mfrow = c(1, 1))
ts.plot(X3, fit3$residuals, col = c(1, 2), main = "X3 vs Residuos AR(1)")

# Verificacion de ruido blanco en los residuos.
par(mfrow = c(2, 1))
acf(fit3$residuals, ylim = c(-1, 1), main = "ACF Residuos X3")
pacf(fit3$residuals, ylim = c(-1, 1), main = "PACF Residuos X3")

### 3. Evaluacion predictiva ex-post (ultimas 12 observaciones: t = 189..200)
X3_train    <- X3[1:188]
fit3_expost <- arima(X3_train, c(1, 0, 0))
pred3       <- predict(fit3_expost, n.ahead = 12)

inf3 <- pred3$pred - 2 * pred3$se
sup3 <- pred3$pred + 2 * pred3$se
minx <- min(X3, inf3)
maxx <- max(X3, sup3)

par(mfrow = c(1, 1))
ts.plot(X3, pred3$pred, col = c(4, 2), ylim = c(minx, maxx),
        main = "Prediccion ex-post X3 (AR(1))", ylab = "X3")
lines(inf3, col = "blue", lty = "dashed")
lines(sup3, col = "blue", lty = "dashed")

errors3 <- X3[189:200] - pred3$pred
ts.plot(errors3, col = 2, main = "Errores ex-post X3")
abline(h = 0, lty = "dashed")

eqm3  <- sum(errors3 * errors3) / 12
reqm3 <- eqm3^(0.5)
eam3  <- sum(abs(errors3)) / 12
epam3 <- sum(abs(errors3 / X3[189:200])) / 12
eqm3; reqm3; eam3; epam3

### 4. Prediccion ex-ante (24 periodos futuros: t = 201..224)
pred3_fut <- predict(fit3, n.ahead = 24)
inf3_fut  <- pred3_fut$pred - 2 * pred3_fut$se
sup3_fut  <- pred3_fut$pred + 2 * pred3_fut$se

par(mfrow = c(1, 1))
ts.plot(X3, pred3_fut$pred, col = c(4, 2),
        ylim = range(X3, inf3_fut, sup3_fut),
        main = "Prediccion ex-ante X3 (24 periodos)", ylab = "X3")
lines(inf3_fut, col = "blue", lty = "dashed")
lines(sup3_fut, col = "blue", lty = "dashed")

### 5. Exportacion de figura compuesta (2x3)
graphics.off()
png("figures/fig_X3_completa.png", width = 1600, height = 900, res = 120)
par(mfrow = c(2, 3), mar = c(4, 4, 3.8, 1.5), cex.main = 1.05)

# Fila 1: Identificacion
plot.ts(X3, col = 4, main = "Serie X3", ylab = "X3")
acf(X3, ylim = c(-1, 1), main = "ACF X3")
pacf(X3, ylim = c(-1, 1), main = "PACF X3")

# Fila 2: Diagnosis de residuos y prediccion ex-post con zoom en t = 160..200
acf(fit3$residuals, ylim = c(-1, 1), main = "ACF Residuos AR(1)")
pacf(fit3$residuals, ylim = c(-1, 1), main = "PACF Residuos AR(1)")

ylim_zoom3 <- range(X3[160:200], inf3, sup3)
ts.plot(X3, pred3$pred, col = c(4, 2), xlim = c(160, 200), ylim = ylim_zoom3,
        main = "Prediccion ex-post X3 (zoom)", ylab = "X3")
lines(inf3, col = "blue", lty = "dashed")
lines(sup3, col = "blue", lty = "dashed")

dev.off()
par(mfrow = c(1, 1))


# ==============================================================================
# SERIE X4 (n = 300) -> Modelo seleccionado: Tendencia lineal + AR(2)
# ==============================================================================

### 1. Identificacion y comparacion de transformaciones (determinista vs estocastica)
# X4 muestra una tendencia creciente clara. Comparamos dos enfoques:
#   - Opcion A: extraer tendencia lineal determinista por MCO (lm).
#   - Opcion B: aplicar primera diferencia regular (diff).
par(mfrow = c(1, 1))
plot.ts(X4, col = 4, main = "Serie X4", ylab = "X4")

par(mfrow = c(2, 1))
acf(X4, ylim = c(-1, 1), main = "ACF X4")
pacf(X4, ylim = c(-1, 1), main = "PACF X4")

# --- Opcion A: Eliminacion de tendencia lineal determinista ---
trend4 <- lm(X4 ~ c(1:length(X4)))
summary(trend4)
X4_lt  <- ts(residuals(trend4)) # Componente estacionaria sin tendencia

par(mfrow = c(1, 1))
plot.ts(X4_lt, col = 4, main = "Residuos tendencia lineal (X4_lt)", ylab = "X4_lt")

# En X4_lt la PACF se corta en el retardo 2 y la ACF oscila amortiguada
# (raices complejas conjugadas) -> claro patron de un AR(2).
par(mfrow = c(2, 1))
acf(X4_lt, ylim = c(-1, 1), main = "ACF X4_lt")
pacf(X4_lt, ylim = c(-1, 1), main = "PACF X4_lt")

# --- Opcion B: Primera diferencia (para contraste) ---
dX4 <- diff(X4)
par(mfrow = c(1, 1))
ts.plot(dX4, col = 4, main = "Primera diferencia: diff(X4)", ylab = "dX4")

par(mfrow = c(2, 1))
acf(dX4, ylim = c(-1, 1), main = "ACF diff(X4)")
pacf(dX4, ylim = c(-1, 1), main = "PACF diff(X4)")

### 2. Estimacion y diagnosis de residuos (comparando ambos enfoques)
# Modelo elegido (Opcion A): AR(2) sobre la serie sin tendencia lineal.
fit4_lt <- arima(X4_lt, c(2, 0, 0))
fit4_lt

par(mfrow = c(1, 1))
ts.plot(X4_lt, fit4_lt$residuals, col = c(1, 2), main = "X4_lt vs Residuos AR(2)")

par(mfrow = c(2, 1))
acf(fit4_lt$residuals, ylim = c(-1, 1), main = "ACF Residuos Lineal + AR(2)")
pacf(fit4_lt$residuals, ylim = c(-1, 1), main = "PACF Residuos Lineal + AR(2)")

# Alternativa descartada (Opcion B): ARIMA(2,1,1) directo sobre X4.
# Al estimarlo aparece ma1 ~ -0.913 (raiz muy cercana a 1 en la parte MA),
# sintoma clasico de sobrediferenciacion: el factor MA cancela (1 - B).
# Ademas, arima() sin deriva no proyectaria la pendiente creciente en el futuro.
fit4 <- arima(X4, c(2, 1, 1))
fit4

par(mfrow = c(1, 1))
ts.plot(X4, fit4$residuals, col = c(1, 2), main = "X4 vs Residuos ARIMA(2,1,1)")

par(mfrow = c(2, 1))
acf(fit4$residuals, ylim = c(-1, 1), main = "ACF Residuos ARIMA(2,1,1)")
pacf(fit4$residuals, ylim = c(-1, 1), main = "PACF Residuos ARIMA(2,1,1)")

### 3. Evaluacion predictiva ex-post (ultimas 12 observaciones: t = 289..300)
# Entrenamos TANTO la recta de tendencia como el AR(2) solo con los primeros
# 288 datos para evaluar de forma honesta sin fuga de informacion futura.
t_train  <- 1:288
X4_train <- X4[1:288]

trend4_train   <- lm(X4_train ~ t_train)
res4_train     <- ts(residuals(trend4_train))
fit4_lt_expost <- arima(res4_train, c(2, 0, 0))

# Prediccion total = proyeccion de la recta lineal + prediccion AR(2).
t_test     <- 289:300
pred_trend <- coef(trend4_train)[1] + coef(trend4_train)[2] * t_test
pred_ar    <- predict(fit4_lt_expost, n.ahead = 12)

pred4_lt <- ts(pred_trend + as.numeric(pred_ar$pred), start = 289)
inf4_lt  <- pred4_lt - 2 * as.numeric(pred_ar$se)
sup4_lt  <- pred4_lt + 2 * as.numeric(pred_ar$se)
minx     <- min(X4, inf4_lt)
maxx     <- max(X4, sup4_lt)

par(mfrow = c(1, 1))
ts.plot(X4, pred4_lt, col = c(4, 2), ylim = c(minx, maxx),
        main = "Prediccion ex-post X4 (Lineal + AR(2))", ylab = "X4")
lines(inf4_lt, col = "blue", lty = "dashed")
lines(sup4_lt, col = "blue", lty = "dashed")

errors4_lt <- X4[289:300] - pred4_lt
ts.plot(errors4_lt, col = 2, main = "Errores ex-post X4")
abline(h = 0, lty = "dashed")

eqm4_lt  <- sum(errors4_lt * errors4_lt) / 12
reqm4_lt <- eqm4_lt^(0.5)
eam4_lt  <- sum(abs(errors4_lt)) / 12
epam4_lt <- sum(abs(errors4_lt / X4[289:300])) / 12
eqm4_lt; reqm4_lt; eam4_lt; epam4_lt

### 4. Prediccion ex-ante (24 periodos futuros: t = 301..324)
# Usamos trend4 y fit4_lt ajustados sobre los 300 datos completos.
t_fut          <- 301:324
pred_trend_fut <- coef(trend4)[1] + coef(trend4)[2] * t_fut
pred_ar_fut    <- predict(fit4_lt, n.ahead = 24)

pred4_fut <- ts(pred_trend_fut + as.numeric(pred_ar_fut$pred), start = 301)
inf4_fut  <- pred4_fut - 2 * as.numeric(pred_ar_fut$se)
sup4_fut  <- pred4_fut + 2 * as.numeric(pred_ar_fut$se)

par(mfrow = c(1, 1))
ts.plot(X4, pred4_fut, col = c(4, 2),
        ylim = range(X4, inf4_fut, sup4_fut),
        main = "Prediccion ex-ante X4 (24 periodos)", ylab = "X4")
lines(inf4_fut, col = "blue", lty = "dashed")
lines(sup4_fut, col = "blue", lty = "dashed")

### 5. Exportacion de figura compuesta (2x3) para el informe LaTeX
graphics.off()
png("figures/fig_X4_completa.png", width = 1600, height = 900, res = 120)
par(mfrow = c(2, 3), mar = c(4, 4, 3.8, 1.5), cex.main = 1.05)

# Fila 1: Serie X4 con recta de tendencia superpuesta + ACF/PACF sin tendencia
plot.ts(X4, col = 4, main = "Serie X4 y tendencia lineal", ylab = "X4")
abline(trend4, col = 2, lty = 2, lwd = 1.5)
acf(X4_lt, ylim = c(-1, 1), main = "ACF X4 sin tendencia")
pacf(X4_lt, ylim = c(-1, 1), main = "PACF X4 sin tendencia")

# Fila 2: Diagnosis de residuos AR(2) y prediccion ex-post con zoom en t = 255..300
acf(fit4_lt$residuals, ylim = c(-1, 1), main = "ACF Residuos Lineal + AR(2)")
pacf(fit4_lt$residuals, ylim = c(-1, 1), main = "PACF Residuos Lineal + AR(2)")

ylim_zoom4 <- range(X4[255:300], inf4_lt, sup4_lt)
ts.plot(X4, pred4_lt, col = c(4, 2), xlim = c(255, 300), ylim = ylim_zoom4,
        main = "Prediccion ex-post X4 (zoom)", ylab = "X4")
lines(inf4_lt, col = "blue", lty = "dashed")
lines(sup4_lt, col = "blue", lty = "dashed")

dev.off()
par(mfrow = c(1, 1))


# ==============================================================================
# SERIE X5 (n = 200) -> Modelo seleccionado: ARIMA(0,1,1) (por menor AIC)
# ==============================================================================

### 1. Identificacion y transformacion a estacionariedad
# X5 no es estacionaria en media (ACF con decaimiento lento).
par(mfrow = c(1, 1))
plot.ts(X5, col = 4, main = "Serie X5", ylab = "X5")

par(mfrow = c(2, 1))
acf(X5, ylim = c(-1, 1), main = "ACF X5")
pacf(X5, ylim = c(-1, 1), main = "PACF X5")

# Aplicamos primera diferencia regular: dX5_t = X5_t - X5_{t-1}.
dX5 <- diff(X5)
par(mfrow = c(1, 1))
ts.plot(dX5, col = 4, main = "Primera diferencia: diff(X5)", ylab = "dX5")

# En dX5 todas las barras desde lag 2 caen dentro de bandas y solo lag 1 asoma
# ligeramente -> tres candidatos plausibles: ARIMA(0,1,0), ARIMA(0,1,1) y ARIMA(1,1,0).
par(mfrow = c(2, 1))
acf(dX5, ylim = c(-1, 1), main = "ACF diff(X5)")
pacf(dX5, ylim = c(-1, 1), main = "PACF diff(X5)")

### 2. Estimacion, comparacion de candidatos por AIC y diagnosis de residuos
fit5_010 <- arima(X5, c(0, 1, 0)) # Paseo aleatorio
fit5_011 <- arima(X5, c(0, 1, 1)) # MA(1) sobre dX5
fit5_110 <- arima(X5, c(1, 1, 0)) # AR(1) sobre dX5

fit5_010
fit5_011
fit5_110

# Comparamos los tres modelos mediante AIC (penaliza complejidad: -2*logLik + 2*k)
# y varianza residual estimada (sigma^2). Cuanto menor es el AIC, mejor el modelo.
comp5 <- data.frame(
  Modelo = c("ARIMA(0,1,0)", "ARIMA(0,1,1)", "ARIMA(1,1,0)"),
  AIC    = c(fit5_010$aic, fit5_011$aic, fit5_110$aic),
  Sigma2 = c(fit5_010$sigma2, fit5_011$sigma2, fit5_110$sigma2)
)
comp5

# Seleccion automatica del modelo con menor AIC (gana ARIMA(0,1,1)).
modelos5 <- list(fit5_010, fit5_011, fit5_110)
ordenes5 <- list(c(0, 1, 0), c(0, 1, 1), c(1, 1, 0))
mejor5   <- which.min(comp5$AIC)

fit5   <- modelos5[[mejor5]]
orden5 <- ordenes5[[mejor5]]
comp5[mejor5, ]

# Diagnosis de residuos del modelo ganador (deben ser ruido blanco).
par(mfrow = c(1, 1))
ts.plot(X5, fit5$residuals, col = c(1, 2), main = "X5 vs Residuos Modelo Elegido")

par(mfrow = c(2, 1))
acf(fit5$residuals, ylim = c(-1, 1), main = "ACF Residuos X5")
pacf(fit5$residuals, ylim = c(-1, 1), main = "PACF Residuos X5")

### 3. Evaluacion predictiva ex-post (ultimas 12 observaciones: t = 189..200)
X5_train    <- X5[1:188]
fit5_expost <- arima(X5_train, orden5)
pred5       <- predict(fit5_expost, n.ahead = 12)

inf5 <- pred5$pred - 2 * pred5$se
sup5 <- pred5$pred + 2 * pred5$se
minx <- min(X5, inf5)
maxx <- max(X5, sup5)

par(mfrow = c(1, 1))
ts.plot(X5, pred5$pred, col = c(4, 2), ylim = c(minx, maxx),
        main = "Prediccion ex-post X5 (ARIMA(0,1,1))", ylab = "X5")
lines(inf5, col = "blue", lty = "dashed")
lines(sup5, col = "blue", lty = "dashed")

errors5 <- X5[189:200] - pred5$pred
ts.plot(errors5, col = 2, main = "Errores ex-post X5")
abline(h = 0, lty = "dashed")

eqm5  <- sum(errors5 * errors5) / 12
reqm5 <- eqm5^(0.5)
eam5  <- sum(abs(errors5)) / 12
epam5 <- sum(abs(errors5 / X5[189:200])) / 12
eqm5; reqm5; eam5; epam5

### 4. Prediccion ex-ante (24 periodos futuros: t = 201..224)
pred5_fut <- predict(fit5, n.ahead = 24)
inf5_fut  <- pred5_fut$pred - 2 * pred5_fut$se
sup5_fut  <- pred5_fut$pred + 2 * pred5_fut$se

par(mfrow = c(1, 1))
ts.plot(X5, pred5_fut$pred, col = c(4, 2),
        ylim = range(X5, inf5_fut, sup5_fut),
        main = "Prediccion ex-ante X5 (24 periodos)", ylab = "X5")
lines(inf5_fut, col = "blue", lty = "dashed")
lines(sup5_fut, col = "blue", lty = "dashed")

### 5. Exportacion de figura compuesta (2x3) para el informe LaTeX
graphics.off()
png("figures/fig_X5_completa.png", width = 1600, height = 900, res = 120)
par(mfrow = c(2, 3), mar = c(4, 4, 3.8, 1.5), cex.main = 1.05)

# Fila 1: Serie original en niveles y correlogramas de la primera diferencia
plot.ts(X5, col = 4, main = "Serie X5", ylab = "X5")
acf(dX5, ylim = c(-1, 1), main = "ACF diff(X5)")
pacf(dX5, ylim = c(-1, 1), main = "PACF diff(X5)")

# Fila 2: Diagnosis de residuos y prediccion ex-post con zoom en t = 160..200
acf(fit5$residuals, ylim = c(-1, 1), main = "ACF Residuos ARIMA(0,1,1)")
pacf(fit5$residuals, ylim = c(-1, 1), main = "PACF Residuos ARIMA(0,1,1)")

ylim_zoom5 <- range(X5[160:200], inf5, sup5)
ts.plot(X5, pred5$pred, col = c(4, 2), xlim = c(160, 200), ylim = ylim_zoom5,
        main = "Prediccion ex-post X5 (zoom)", ylab = "X5")
lines(inf5, col = "blue", lty = "dashed")
lines(sup5, col = "blue", lty = "dashed")

dev.off()
par(mfrow = c(1, 1))


# ==============================================================================
# 6. TABLA RESUMEN DE METRICAS EX-POST PARA EL INFORME
# ==============================================================================
resumen_expost <- data.frame(
  Serie  = c("X1", "X2", "X3", "X4", "X5"),
  Modelo = c("AR(1)", "ARIMA(0,1,1)", "AR(1)", "Lineal + AR(2)", "ARIMA(0,1,1)"),
  EQM    = round(c(eqm1, eqm2, eqm3, eqm4_lt, eqm5), 4),
  REQM   = round(c(reqm1, reqm2, reqm3, reqm4_lt, reqm5), 4),
  EAM    = round(c(eam1, eam2, eam3, eam4_lt, eam5), 4),
  EPAM   = round(c(epam1, epam2, epam3, epam4_lt, epam5), 4)
)
resumen_expost
