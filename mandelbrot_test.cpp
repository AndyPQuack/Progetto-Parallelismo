#include <iostream>
#include <cstdlib>
#include <vector>  
#include <chrono>  

#ifdef _OPENMP
#include <omp.h>
#endif

using namespace std;
using namespace std::chrono; 

void get_color(int iter, int max_iter, int &r, int &g, int &b) {
    if (iter == max_iter) {
        // Il centro del frattale rimane sempre nero profondo
        r = 0; g = 0; b = 0; 
    } else {
        // IL TRUCCO: Ciclo dei colori continuo!
        // Cambia questo valore per variare la "frequenza" delle strisce di colore
        int color_speed = 100; 
        
        // Usiamo l'operatore Modulo (%) per far ripartire 't' da zero ogni 100 iterazioni
        double t = (double)(iter % color_speed) / (double)color_speed;
        
        // La tua stessa fantastica formula polinomiale per i colori
        b = (int)(9 * (1 - t) * t * t * t * 255);
        g = (int)(15 * (1 - t) * (1 - t) * t * t * 255);
        r = (int)(8.5 * (1 - t) * (1 - t) * (1 - t) * t * 255);
    }
}

int main(int argc, char* argv[]) {
    // 2. Modificato il controllo da 8 a 9 parametri
    if (argc < 10 || argc > 11) {
        cerr << "Errore: numero di parametri errato." << endl;
        return 1;
        }

    int width = atoi(argv[1]);
    int height = atoi(argv[2]);
    int max_iter = atoi(argv[3]);
    double x_min = atof(argv[4]);
    double x_max = atof(argv[5]);
    double y_min = atof(argv[6]);
    double y_max = atof(argv[7]);
    

    int num_threads = atoi(argv[8]);

    int save_image = atoi(argv[9]);

    string schedule_type = "dynamic";
    if (argc == 11) {
        schedule_type = argv[10];
    }

    #ifdef _OPENMP
    omp_set_dynamic(0); // Spento il salvavita
    omp_set_num_threads(num_threads); // Impostati i thread
    if (schedule_type == "static") {
        omp_set_schedule(omp_sched_static, 0); // 0 significa usa la dimensione del blocco (chunk) di default
    } else if (schedule_type == "guided") {
        omp_set_schedule(omp_sched_guided, 0);
    } else {
        omp_set_schedule(omp_sched_dynamic, 0);
    }
    #endif

    (void)num_threads;

    #ifdef _OPENMP
    omp_set_num_threads(num_threads);
    #endif

    double dx = (x_max - x_min) / width;
    double dy = (y_max - y_min) / height;

    vector<int> image_data(width * height);

    
    auto start_time = high_resolution_clock::now();


#pragma omp parallel for
for (int py = 0; py < height; ++py) {
    double y0 = y_max - py * dy; 
    
    // Forza il compilatore a usare istruzioni vettoriali sul ciclo interno
    #pragma omp simd
    for (int px = 0; px < width; ++px) {
        double x0 = x_min + px * dx;
        double x = 0.0;
        double y = 0.0;
        int iteration = 0;

        while (x * x + y * y <= 4.0 && iteration < max_iter) {
            double xtemp = x * x - y * y + x0;
            y = 2 * x * y + y0;
            x = xtemp;
            iteration++;
        }
        image_data[py * width + px] = iteration;
    }
}
    auto end_time = high_resolution_clock::now();
    auto duration = duration_cast<milliseconds>(end_time - start_time);

    // ==========================================
    // FINE FASE 1
    // ==========================================
    if (save_image == 0) {
        // MODALITÀ TEST: Stampa "Thread,Pixel,Tempo" e chiude
        // Calcoliamo i pixel totali (usiamo long long per evitare limiti di memoria se fai immagini 8K)
        long long total_pixels = (long long)width * height;
        // cout << num_threads << "," << total_pixels << "," << max_iter << "," << schedule_type << "," << duration.count() << "\n";
        cout << duration.count() << ",";
        return 0; 
    }


    cerr << "Calcolo completato in: " << duration.count() << " millisecondi." << endl;
    cerr << "Salvataggio dell'immagine in corso..." << endl;

    
    cout << "P3\n";
    cout << width << " " << height << "\n";
    cout << "255\n"; 

    for (int py = 0; py < height; ++py) {
        for (int px = 0; px < width; ++px) {
            // Rileggiamo i dati sequenzialmente (la scrittura su file NON deve essere parallela)
            int iteration = image_data[py * width + px];
            
            int r, g, b;
            get_color(iteration, max_iter, r, g, b);
            cout << r << " " << g << " " << b << " ";
        }
        cout << "\n"; 
    }

    return 0;
}