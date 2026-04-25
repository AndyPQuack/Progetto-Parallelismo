CXX = g++
CXXFLAGS = -Wall -O2 -march=native -mtune=native  #flag per ottimizzazione HW
SEQFLAGS = -Wno-unknown-pragmas
OMPFLAGS = -fopenmp

SRC = mandelbrot.cpp
#SRC = mandelbrot_test.cpp 
TARGET_SEQ = mandelbrot_seq.exe
TARGET_PAR = mandelbrot_par.exe

# TARGET_SEQ = mandelbrot_test_seq.exe
# TARGET_PAR = mandelbrot_test_par.exe

# Parametri standard
WIDTH = 3840
HEIGHT = 2160
MAX_ITER = 10000

#Mio zoom
# X_MIN = 0.325
# X_MAX = 0.508
# Y_MIN = -0.426
# Y_MAX = -0.296

#Seahorse valley
X_MIN = -0.758643
X_MAX = -0.728643
Y_MIN = 0.123387
Y_MAX = 0.140263

#Elephant Valley
# X_MIN = 0.250000
# X_MAX = 0.300000
# Y_MIN = -0.014062
# Y_MAX = 0.014062

 #MINI-MANDELBROT 
# X_MIN = -1.774380
# X_MAX = -1.764380
# Y_MIN = -0.002812
# Y_MAX = 0.002812


# TRIPLE SPIRALS
# X_MIN = -0.118000
# X_MAX = -0.058000
# Y_MIN = 0.637125
# Y_MAX = 0.670875



#frattale totale
# X_MIN = -2.5
# X_MAX = 1.0
# Y_MIN = -1.0
# Y_MAX = 1.0

TEST_RUNS = 40
THREAD_LIST = 2 4 8 16 32 64 128 256 512 1024 2400 4800 8000 11200 14400 17008
WORKLOAD_THREADS = 8
WORKLOAD_SIZES = 100 300 500 800 1000 2000 4000 5000
ITER_LIST = 10 20 50 100 250 500 1000 2500 5000 7500 10000 20000
WEAK_PAIRS = 1_1000 2_1414 4_2000 8_2828 16_4000 32_5656 64_8000
SCHEDULE_LIST = static dynamic guided

# Numero di thread di default 
THREADS ?= 8

# Regola di default: compila i file .exe ma non li esegue
all: $(TARGET_SEQ) $(TARGET_PAR)


# 1. REGOLE DI COMPILAZIONE
$(TARGET_SEQ): $(SRC)
	$(CXX) $(CXXFLAGS) $(SEQFLAGS) $(SRC) -o $(TARGET_SEQ)

$(TARGET_PAR): $(SRC)
	$(CXX) $(CXXFLAGS) $(OMPFLAGS) $(SRC) -o $(TARGET_PAR)


# 2. COMANDI DI ESECUZIONE SEPARATI

run_seq: $(TARGET_SEQ)
	@echo Esecuzione versione Sequenziale...
	$(TARGET_SEQ) $(WIDTH) $(HEIGHT) $(MAX_ITER) $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) 1 1 > output_seq.ppm

run_par: $(TARGET_PAR)
	@echo Esecuzione versione Parallela con $(THREADS) thread...
	$(TARGET_PAR) $(WIDTH) $(HEIGHT) $(MAX_ITER) $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) $(THREADS) 1 > output_par.ppm


# 3. COMANDO DI CONFRONTO (TEST DI CORRETTEZZA)
compare: 
	@echo Confronto binario tra sequenziale e parallelo...
	fc /b output_seq.ppm output_par.ppm

clean_image:
	del /f /q $(TARGET_SEQ) $(TARGET_PAR) *.ppm

# 4. BENCHMARK (TEST DI PERFORMANCE)

test_seq: $(TARGET_SEQ)
	@echo Avvio test Sequenziale ($(TEST_RUNS) esecuzioni)...
	@echo Thread,Pixels,Iterations,Schedule,Time_ms > times_seq.csv
	@FOR /L %%i IN (1, 1, $(TEST_RUNS)) DO @( \
		$(TARGET_SEQ) $(WIDTH) $(HEIGHT) $(MAX_ITER) $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) 1 0 >> times_seq.csv \
	)
	@echo Test completato! Risultati salvati in times_seq.csv

# Test 1: Strong Scaling (Problema fisso, Thread variabili)
test_par: $(TARGET_PAR)
	@echo Avvio test Strong Scaling per i thread: $(THREAD_LIST)
	@echo Thread,Pixels,Iterations,Schedule,Time_ms > times_par.csv
	@FOR %%t IN ($(THREAD_LIST)) DO @( \
		echo Esecuzione gruppo con %%t thread... & \
		FOR /L %%i IN (1, 1, $(TEST_RUNS)) DO @( \
			$(TARGET_PAR) $(WIDTH) $(HEIGHT) $(MAX_ITER) $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) %%t 0 >> times_par.csv \
		) \
	)
	@echo Test completato! Risultati salvati in times_par.csv

# Test 2: Workload Scaling (Thread fissi, Pixel variabili)
test_workload_par: $(TARGET_PAR)
	@echo Avvio test Workload Scaling con $(WORKLOAD_THREADS) thread fissi...
	@echo Thread,Pixels,Iterations,Schedule,Time_ms > times_workload.csv
	@FOR %%s IN ($(WORKLOAD_SIZES)) DO @( \
		echo Esecuzione risoluzione %%s x %%s... & \
		FOR /L %%i IN (1, 1, $(TEST_RUNS)) DO @( \
			$(TARGET_PAR) %%s %%s $(MAX_ITER) $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) $(WORKLOAD_THREADS) 0 >> times_workload.csv \
		) \
	)
	@echo Test completato! Risultati salvati in times_workload.csv

# Pulizia esclusiva dei file CSV dei test
clean_csv:
	@echo Eliminazione dei file CSV...
	del /f /q *.csv



# Test 4: Workload Scaling Sequenziale (1 Thread fisso, Pixel variabili)
test_workload_seq: $(TARGET_SEQ)
	@echo Avvio test Workload Scaling Sequenziale...
	@echo Thread,Pixels,Iterations,Schedule,Time_ms > times_workload_seq.csv
	@FOR %%s IN ($(WORKLOAD_SIZES)) DO @( \
		echo Esecuzione risoluzione %%s x %%s... & \
		FOR /L %%i IN (1, 1, $(TEST_RUNS)) DO @( \
			$(TARGET_SEQ) %%s %%s $(MAX_ITER) $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) 1 0 >> times_workload_seq.csv \
		) \
	)
	@echo Test completato! Risultati salvati in times_workload_seq.csv

# Test 5: Iteration Scaling Sequenziale (Pixel fissi, Thread=1, Iterazioni variabili)
test_workload_iter_seq: $(TARGET_SEQ)
	@echo Avvio test Variazione Iterazioni Sequenziale...
	@echo Thread,Pixels,Iterations,Schedule,Time_ms > times_iter_seq.csv
	@FOR %%k IN ($(ITER_LIST)) DO @( \
		echo Esecuzione con %%k iterazioni... & \
		FOR /L %%i IN (1, 1, $(TEST_RUNS)) DO @( \
			$(TARGET_SEQ) $(WIDTH) $(HEIGHT) %%k $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) 1 0 >> times_iter_seq.csv \
		) \
	)
	@echo Test completato! Risultati salvati in times_iter_seq.csv

# Test 6: Iteration Scaling Parallelo (Pixel fissi, Thread fissi, Iterazioni variabili)
test_workload_iter_par: $(TARGET_PAR)
	@echo Avvio test Variazione Iterazioni Parallela con $(WORKLOAD_THREADS) thread...
	@echo Thread,Pixels,Iterations,Schedule,Time_ms > times_iter_par.csv
	@FOR %%k IN ($(ITER_LIST)) DO @( \
		echo Esecuzione con %%k iterazioni... & \
		FOR /L %%i IN (1, 1, $(TEST_RUNS)) DO @( \
			$(TARGET_PAR) $(WIDTH) $(HEIGHT) %%k $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) $(WORKLOAD_THREADS) 0 >> times_iter_par.csv \
		) \
	)
	@echo Test completato! Risultati salvati in times_iter_par.csv



# 7. TEST WEAK SCALING (Ciclo Accoppiato Automatico)

test_weak_scaling: $(TARGET_PAR)
	@echo Avvio test Weak Scaling...
	@echo Thread,Pixels,Iterations,Schedule,Time_ms > weakscaling.csv
	@FOR %%A IN ($(WEAK_PAIRS)) DO @FOR /F "tokens=1,2 delims=_" %%T IN ("%%A") DO @( \
		echo Esecuzione Weak Scaling con %%T thread e lato %%U x %%U... & \
		FOR /L %%i IN (1, 1, $(TEST_RUNS)) DO @( \
			$(TARGET_PAR) %%U %%U $(MAX_ITER) $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) %%T 0 >> weakscaling.csv \
		) \
	)
	@echo Test Weak Scaling completato! Risultati salvati in weakscaling.csv


# Test 7: Schedule Scaling (Thread e Pixel fissi, cambia lo scheduler)
test_schedule: $(TARGET_PAR)
	@echo Avvio test Schedulatori OpenMP...
	@echo Thread,Pixels,Iterations,Schedule,Time_ms > times_schedule.csv
	@FOR %%s IN ($(SCHEDULE_LIST)) DO @( \
		echo Esecuzione test con schedule: %%s... & \
		FOR /L %%i IN (1, 1, $(TEST_RUNS)) DO @( \
			$(TARGET_PAR) $(WIDTH) $(HEIGHT) $(MAX_ITER) $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) $(WORKLOAD_THREADS) 0 %%s >> times_schedule.csv \
		) \
	)
	@echo Test completato! Risultati salvati in times_schedule.csv



run_all_tests: test_seq test_par test_workload_par test_workload_seq test_workload_iter_seq test_workload_iter_par test_weak_scaling test_schedule
	@echo ====================================================
	@echo TUTTI I TEST SONO STATI COMPLETATI CON SUCCESSO!
	@echo Controlla i vari file .csv generati nella cartella.
	@echo ====================================================

# Esegue il programma TEST_RUNS volte stampando solo i tempi a terminale
run_par_multi_term: $(TARGET_PAR)
	@echo Thread,Pixels,Iterations,Schedule,Time_ms
	@cmd /c "FOR /L %%i IN (1, 1, $(TEST_RUNS)) DO @$(TARGET_PAR) $(WIDTH) $(HEIGHT) $(MAX_ITER) $(X_MIN) $(X_MAX) $(Y_MIN) $(Y_MAX) $(THREADS) 0"
