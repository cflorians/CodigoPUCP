#include <iostream>
#include <vector>
#include <map>
#include <ctime>
#include <cmath>
#include <algorithm>
using namespace std;

#define ITERACIONES 50
#define NUMIND 20
#define TSELECCION 0.5
#define PCASAMIENTO 0.5
#define TMUTACION 0.3

#define M 5
#define N 7

void cargaDatos(vector<vector<int>>& o, vector<int>& c) {
    o.push_back({3,4,5,3,6});
    o.push_back({3,2,1,2,5});
    o.push_back({1,8,5,3,1});
    o.push_back({3,6,4,6,3});
    o.push_back({8,2,10,4,9});
    o.push_back({7,6,3,2,3});
    o.push_back({4,5,1,3,6});

    c.push_back(2);
    c.push_back(3);
    c.push_back(1);
    c.push_back(4);
    c.push_back(3);
}

bool aberracion(vector<int>ind, const vector<vector<int>>& o,const vector<int>& c) {
    // Es una aberración cuando:
    // - La cantidad de operadores que tiene una maquina supera
    //   su capacidad
    // - Hay algún operador sin maquina asignada
    vector<int> maquinas(M,0);
    for (int i:ind) {
        maquinas[i-1]++;
    }
    // ahora en maquinas tenemos la cantidad de operadores que tiene cada maquina
    // verificamos 2 cosas:
    // 1. ninguno supere a su equivalente en el vector c
    // 2. que ninguno sea 0
    for (int i=0; i<M; i++) {
        if (maquinas[i] > c[i]) return true; // si supera la capacidad de la maquina
        if (maquinas[i] == 0) return true; // si es que es 0
    }

    return false;
}

void generapoblacion(vector<vector<int>> &poblacion,
                     const vector<vector<int>>& o,const vector<int>& c) {
    int cont=0;
    srand(time(NULL));
    while (cont<NUMIND) {
        vector<int> individuo;
        // aqui también cambiar
        for (int i=0; i<N; i++)
            individuo.push_back(rand()%M + 1);
        if (!aberracion(individuo,o,c)) {
            poblacion.push_back(individuo);
            cont++;
        }
    }
}

int calculafitness(vector<int>cromo,const vector<vector<int>>& o) {
    int sumap=0;
    for(int i=0;i<cromo.size();i++) {
        // 5 1 2 4 3 1 5
        sumap += o[i][cromo[i] - 1];
    }
    return sumap;
}


void calculasupervivencia(vector<vector<int>>poblacion, vector<int> &supervivencia,
                          const vector<vector<int>>& o) {
    int sumafitness=0;
    for(int i=0;i<poblacion.size();i++)
        sumafitness+=calculafitness(poblacion[i],o);
    for (int i=0;i<poblacion.size();i++) {
        int superfit;
        superfit=round(100*(double)calculafitness(poblacion[i],o)/sumafitness);
        supervivencia.push_back(superfit);
    }
}

int cargaruleta(vector<int >supervivencia,int *ruleta) {
    int cont=0;
    for (int i=0;i<supervivencia.size();i++)
        for (int j=0;j<supervivencia[i];j++) {
            ruleta[cont++]=i;
        }

    return cont;
}

void seleccion(vector<vector<int>>poblacion,vector<vector<int>> &padres,
               const vector<vector<int>>& o) {
    int ruleta[120]{-1};
    vector<int>supervivencia;
    calculasupervivencia(poblacion,supervivencia,o);
    int cantTickets = cargaruleta(supervivencia,ruleta);
    int npadres = round(poblacion.size()*TSELECCION);

    for (int i=0;i<npadres;i++) {
        int ticket=rand()%cantTickets;
        if (ruleta[ticket]!=-1)
            padres.push_back(poblacion[ruleta[ticket]]);
    }
}

void creahijo(vector<int>padre,vector<int>madre,
              vector<int>&hijo) {
    int posi=round(padre.size()*PCASAMIENTO);

    for (int i=0;i<posi;i++)
        hijo.push_back(padre[i]);
    for (int i=posi;i<madre.size();i++)
        hijo.push_back(madre[i]);
}

void casamiento(vector<vector<int>> &poblacion,vector<vector<int>>padres,
                const vector<vector<int>>& o, const vector<int>& c) {

    for(int i=0;i<padres.size();i++)
        for(int j=0;j<padres.size();j++) {
            if (i!=j) {
                vector<int>hijo;
                creahijo(padres[i],padres[j],hijo);
                if (!aberracion(hijo,o,c))
                    poblacion.push_back(hijo);
            }
        }
}

int decimal(vector<int>ind) {
    int num=0, base = 1;
    for (int i=0;i<ind.size();i++) {
        num+=ind[i]*base;
        base *= M;
    }
    return num;
}

void mataclon(vector<vector<int>> &poblacion) {
    map<int,vector<int>> indunicos;

    for(int i=0;i<poblacion.size();i++) {
        int dec=decimal(poblacion[i]);
        indunicos[dec]=poblacion[i];
    }
    poblacion.clear();
    for(map<int,vector<int>>::iterator it=indunicos.begin();
        it!=indunicos.end();it++) {
        poblacion.push_back(it->second);
        }
}

void mutacion(vector<vector<int>> &poblacion,vector<vector<int>>padres,
              const vector<vector<int>>& o, const vector<int>& c) {
    int nmutaciones=round(padres[0].size()*TMUTACION);
    for (int i=0;i<padres.size();i++) {
        int cont=0;
        while (cont<nmutaciones) {
            int gen=rand()%padres[i].size();
            int nuevo = rand()%M + 1;
            padres[i][gen] = nuevo;
            cont++;
        }
        if (!aberracion(padres[i],o,c))
            poblacion.push_back(padres[i]);
    }
}

void inversion(vector<vector<int>> &poblacion,vector<vector<int>>padres,
               const vector<vector<int>>& o, const vector<int>& c) {

    for (int i=0;i<padres.size();i++) {
        for (int j=0;j<padres[i].size();j++) {
            int nuevo = M - padres[i][j] + 1;
            padres[i][j] = nuevo;
        }
        if (!aberracion(padres[i],o,c))
            poblacion.push_back(padres[i]);
    }
}

void regenerapoblacion(vector<vector<int>> &poblacion,
                       const vector<vector<int>>& o){
    mataclon(poblacion);
    // se evita emplear variables globales
    sort(poblacion.begin(), poblacion.end(),
         [&o](const vector<int>& a, const vector<int>& b) {
            int suma=0, sumb=0;
            for(int i=0;i<a.size();i++)
                suma += calculafitness(a,o);
            for(int i=0;i<b.size();i++)
                sumb += calculafitness(b,o);

            return suma > sumb;
         });
    if (poblacion.size()>NUMIND)
        poblacion.erase(poblacion.begin()+NUMIND,poblacion.end());

}

void muestramejor(vector<vector<int>> poblacion,
                  const vector<vector<int>>& o, const vector<int>& c){
    int mejor=0, ganancia = 0;

    cout << "Operador  Maquina  Ganancia" << endl;
    for (int i=0;i<poblacion[mejor].size();i++) {
        cout << "   " << i + 1 << "         "
             << poblacion[mejor][i] << "        "
             << o[i][poblacion[mejor][i] - 1] << endl;
        ganancia += o[i][poblacion[mejor][i] - 1];
    }

    cout << "La mejor solución tiene como ganancia: " << ganancia << endl;
}

void maquinaAG(const vector<vector<int>>& o, const vector<int>& c) {
    vector<vector<int>> poblacion;
    generapoblacion(poblacion,o,c);

    for(int i=0;i<ITERACIONES;i++) {
        vector<vector<int>>padres;
        seleccion(poblacion,padres,o);
        casamiento(poblacion,padres,o,c);
        mataclon(poblacion);
        mutacion(poblacion,padres,o,c);
        inversion(poblacion,padres,o,c);

        regenerapoblacion(poblacion,o);
    }
    muestramejor(poblacion,o,c);
}

int main() {

    vector<vector <int>> operadores;
    vector<int> capacidadMaquinas;

    cargaDatos(operadores, capacidadMaquinas);

    maquinaAG(operadores, capacidadMaquinas);

    return 0;
}
