make run_seq: Esegue la versione sequenziale e salva l'immagine generata nel file output_seq.ppm.

make run_par: Esegue la versione parallela (utilizzando i thread di default, modificabili passandoli da riga di comando con THREADS=X) e salva l'immagine in output_par.ppm.

make compare: Esegue un confronto binario tra output_seq.ppm e output_par.ppm per verificare che la versione parallela generi esattamente lo stesso risultato di quella sequenziale (test di correttezza).



Tutti i test eseguono il calcolo TEST_RUNS volte (di default 40) senza salvare l'immagine, registrando i tempi in file .csv per l'analisi dei dati.

make test_seq: Esegue un test di base della versione sequenziale, salvando i tempi in times_seq.csv.

make test_par: Esegue il test di Strong Scaling (dimensione del problema fissa, numero di thread variabile). Salva i risultati in times_par.csv.

make test_workload_par: Esegue il test di Workload Scaling parallelo (numero di thread fisso, risoluzione/pixel variabili). Salva in times_workload.csv.

make test_workload_seq: Esegue il test di Workload Scaling sequenziale (risoluzione variabile su singolo thread). Salva in times_workload_seq.csv.

make test_workload_iter_seq: Esegue il test scalando il numero di iterazioni (pixel fissi, iterazioni variabili) in sequenziale. Salva in times_iter_seq.csv.

make test_workload_iter_par: Esegue lo stesso test sulle iterazioni, ma usando la versione parallela con thread fissi. Salva in times_iter_par.csv.

make test_weak_scaling: Esegue il test di Weak Scaling, in cui il carico di lavoro (pixel) aumenta proporzionalmente al numero di thread. Salva in weakscaling.csv.

make test_schedule: Testa l'efficienza dei diversi schedulatori OpenMP (static, dynamic, guided) mantenendo fissi thread e pixel. Salva in times_schedule.csv.


make run_all_tests: Il comando definitivo. Avvia in sequenza tutti i test di performance descritti sopra. Alla fine troverai tutti i file CSV pronti nella cartella.

make run_par_multi_term: Esegue la versione parallela per TEST_RUNS volte, ma invece di salvare in un CSV, stampa i risultati direttamente a terminale.



make clean_image: Elimina gli eseguibili compilati e tutte le immagini .ppm generate.

make clean_csv: Elimina tutti i file di log .csv generati dai test di performance.