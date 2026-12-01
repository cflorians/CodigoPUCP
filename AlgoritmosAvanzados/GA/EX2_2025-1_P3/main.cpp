#include <iostream>
#include <vector>
#include <map>
#include <ctime>
#include <cmath>
#include <algorithm>
using namespace  std;

#define ITERACIONES 50
#define CANT_SERVIDORES 4
#define NUMIND 10
#define TSELECCION 0.5
#define PCASAMIENTO 0.4
#define TMUTACION 0.3

struct Tarea {
    int id;
    int tiempo;
};
struct Servidor {
    int id;
    int carga;
};

bool aberracion(vector<int>ind) {
    // una aberración es aquella que:
    // - No asigno todas las tareas a un servidor
    // - existe un numero fuera de rango
    for (int i: ind) if (i == 0 or i > CANT_SERVIDORES) return true;

    return false;
}

void generapoblacion(vector<vector<int>> &poblacion,
    const vector<Tarea>& t) {
    int cont=0;
    srand(time(NULL));
    while (cont<NUMIND) {
        vector<int> individuo;
        // aqui también cambiar
        for (int i=0; i<t.size(); i++)
            individuo.push_back(rand()%CANT_SERVIDORES + 1);
        if (!aberracion(individuo)) {
            poblacion.push_back(individuo);
            cont++;
        }
    }
}

vector<int> calculaCargas(vector<int>& cromo, const vector<Tarea>& t) {
    vector<int> cargas(CANT_SERVIDORES, 0);
    for (int i=0;i<cromo.size();i++) {
        cargas[cromo[i] - 1] += t[i].tiempo;
    }
    return cargas;
}

int calculafitness(vector<int>cromo,const vector<Tarea>& t) {
    vector<int> cargas = calculaCargas(cromo, t);
    int total = 0;
    for (int i=0;i<t.size();i++) {
        total += t[i].tiempo;
    }
    int cargaMax = 0;
    for (int i=0;i<cargas.size();i++) {
        if (cargaMax < cargas[i]) cargaMax = cargas[i];
    }
    return total - cargaMax;
}

void calculasupervivencia(vector<vector<int>>poblacion,
                          vector<int> &supervivencia,const vector<Tarea>& t) {
    int sumafitness=0;

    for(int i=0;i<poblacion.size();i++)
        sumafitness+=calculafitness(poblacion[i],t);
    for (int i=0;i<poblacion.size();i++) {
        int superfit;
        superfit=round(100*(double)calculafitness(poblacion[i],t)/sumafitness);
        supervivencia.push_back(superfit);
    }
}

int cargaruleta(vector<int >supervivencia,int *ruleta) {
    int cont=0;
    for (int i=0;i<supervivencia.size();i++) {
        for (int j=0;j<supervivencia[i];j++) {
            ruleta[cont++]=i;
        }
    }
    return cont;
}

void seleccion(vector<vector<int>>poblacion,vector<vector<int>> &padres,
   const vector<Tarea>& t, const vector<Servidor>& s) {
    int ruleta[120]{-1};
    vector<int>supervivencia;
    calculasupervivencia(poblacion,supervivencia,t);
    int cantTickets = cargaruleta(supervivencia,ruleta);
    int npadres=round(poblacion.size()*TSELECCION);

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
    const vector<Tarea>& t) {

    for(int i=0;i<padres.size();i++) {
        for(int j=0;j<padres.size();j++) {
            if (i!=j) {
                vector<int>hijo;
                creahijo(padres[i],padres[j],hijo);
                if (!aberracion(hijo))
                    poblacion.push_back(hijo);
            }
        }
    }
}

int decimal(vector<int>ind) {
    int num=0, base = 1;
    for (int i=0;i<ind.size();i++) {
        num+=ind[i]*base;
        base *= (CANT_SERVIDORES + 1);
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
    const vector<Tarea>& t) {
    int nmutaciones=round(padres[0].size()*TMUTACION);
    for (int i=0;i<padres.size();i++) {
        int cont=0;
        while (cont<nmutaciones) {
            int gen=rand()%padres[i].size();
            int nuevo = rand()%CANT_SERVIDORES + 1;
            padres[i][gen]=nuevo;
            cont++;
        }
        if (!aberracion(padres[i]))
            poblacion.push_back(padres[i]);
    }
}
void inversion(vector<vector<int>> &poblacion,vector<vector<int>>padres,
    const vector<Tarea>& t) {

    for (int i=0;i<padres.size();i++) {
        for (int j=0;j<padres[i].size();j++) {
            int nuevo = CANT_SERVIDORES - padres[i][j] + 1;
            padres[i][j] = nuevo;
        }
        if (!aberracion(padres[i]))
            poblacion.push_back(padres[i]);
    }
}

void regenerapoblacion(vector<vector<int>> &poblacion,
        const vector<Tarea>& t){
    mataclon(poblacion);
    // se evita emplear variables globales
    sort(poblacion.begin(), poblacion.end(),
         [&t](const vector<int>& a, const vector<int>& b) {
            int suma=0, sumb=0;
            for(int i=0;i<a.size();i++)
                suma += calculafitness(a, t);
            for(int i=0;i<b.size();i++)
                sumb += calculafitness(b, t);

            return suma > sumb;
         });
    if (poblacion.size()>NUMIND)
        poblacion.erase(poblacion.begin()+NUMIND,poblacion.end());

}

void muestramejor(vector<vector<int>> poblacion,
        const vector<Tarea>& t){
    int mejor=0;
    // puede mejorarse ya que esta muestra mejor lo busca en toda la poblaciÃ³n
    // desde luego se puede asumir que es la posiciÃ³n 0 para nuestro caso
    for(int i=0;i<poblacion.size();i++)
        if(calculafitness(poblacion[mejor],t )<calculafitness(poblacion[i],t))
            mejor=i;

    cout << "[";
    for (int i=0;i<poblacion[mejor].size();i++) {
        cout << poblacion[mejor][i] << (i != poblacion[mejor].size()-1 ? ", " : "]");
    }
    cout << endl;

    vector<int> cargas = calculaCargas(poblacion[mejor], t);
    cout << "Cargas obtenidas:" << endl;
    for (int i=1;i<=CANT_SERVIDORES;i++) {
        cout << "Servidor " << i << ": " << cargas[i-1] << endl;
    }
}

void mochilaAG(const vector<Tarea>& t, const vector<Servidor>& s) {
    vector<vector<int>> poblacion;
    generapoblacion(poblacion, t);

    for(int i=0;i<ITERACIONES;i++) {
        vector<vector<int>>padres;
        seleccion(poblacion,padres,t,s);
        casamiento(poblacion,padres,t);
        mataclon(poblacion);
        mutacion((poblacion),padres,t);
        inversion(poblacion,padres,t);
        regenerapoblacion(poblacion,t);
    }
    muestramejor(poblacion,t);
}

void cargaDatos(vector<Tarea>& t, vector<Servidor>& s) {
    t.push_back({1,15});
    t.push_back({2,10});
    t.push_back({3,8});
    t.push_back({4,20});
    t.push_back({5,5});
    t.push_back({6,12});
    t.push_back({7,18});
    t.push_back({8,7});

    for (int i=1; i <= CANT_SERVIDORES; i++) {
        s.push_back({i, 0});
    }
}

int main() {
    vector<Tarea> tareas;
    vector<Servidor> servidores;

    cargaDatos(tareas, servidores);

    mochilaAG(tareas, servidores);

    return 0;
}
