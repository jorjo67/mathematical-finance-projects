/* ============================================================================
   PROJECTE: Anàlisi i predicció de morositat de la base de dades BAD.xls
   AUTOR:    Jordi Ávila
   ============================================================================ */


/* ----------------------------------------------------------------------------
   1. IMPORTACIÓ I NETEJA DE DADES (PREPROCESSING)
   ---------------------------------------------------------------------------- */

/* Importem el full "dades" de l'Excel a la llibreria temporal WORK */
proc import file="data/bad.xls" 
    out=bad1 dbms=xls replace;
    sheet="dades";
    getnames=yes;
run;

/* Preparem la taula definitiva (bad2) gestionant valors nuls i creant variables noves */
data bad2;
    set bad1;

    /* Identificador únic de client per mantenir l'ordre de files en ajuntar models */
    id_cli = _N_;

    /* 1.1 Guardem avisos (banderes 0/1) abans d'omplir els buits.
       Com que faltar informació sol ser un senyal de risc (patró MNAR), 
       aquestes variables ajudaran molt a l'arbre de decisió més endavant. */
    flag_value_miss   = missing(VALUE);
    flag_debtinc_miss = missing(DEBTINC);
    flag_derog_miss   = missing(DEROG);
    flag_job_miss     = missing(JOB);

    /* 1.2 Omplim els valors absents seguint criteris lògics de negoci */
    if mortdue = . then MORTDUE = 50000;                  /* Hipoteca base estàndard */
    if VALUE = .   then VALUE   = (LOAN + MORTDUE) * 1.5; /* Estimem el valor de la casa segons el deute */
    if YOJ = .     then YOJ     = 0;                      /* Sense antiguitat declarada */
    if DEROG = .   then DEROG   = -1;                     /* -1 per distingir "sense dada" de "0 incidències" */
    if CLAGE = .   then CLAGE   = 0;
    if DELINQ = .  then DELINQ  = 0;
    if NINQ = .    then NINQ    = 0;
    if CLNO = .    then CLNO    = 0;
    if DEBTINC = . then DEBTINC = 45;                     /* Qui no acredita ingressos té risc alt -> posem 45% */
    if DEBTINC < 10 then DEBTINC = 35;                    /* Corregim valors anormalment baixos (<10%) */
    if JOB = ""    then JOB     = "Other";
    if REASON = "" then REASON  = "NK";                   /* NK = Not Known (motiu desconegut) */

    /* 1.3 Suavitzem les variables monetàries amb logaritmes (tenen cues molt llargues) */
    mortdue2 = log(mortdue);
    value2   = log(value);
    loan2    = log(loan);

    /* 1.4 Calculem ràtios financeres útils per avaluar el risc real del client */
    LTV            = (LOAN + MORTDUE) / VALUE;   /* Loan-to-Value: % de la casa que queda hipotecat */
    EQUITY         = VALUE - MORTDUE - LOAN;     /* Marge lliure de garantia que li queda al banc */
    RATIO_DELINQ   = DELINQ / max(CLNO, 1);      /* Proporció de crèdits en mora respecte al total */
    TOTAL_BAD_HIST = max(DEROG, 0) + DELINQ;     /* Suma total d'incidències greus i retards */
run;

/* Fem una ullada ràpida a les mitjanes comparant bons pagadors (0) vs. morosos (1) */
proc means data=bad2 mean std median min max maxdec=2;
    class bad;
    var debtinc delinq derog clage ninq loan mortdue value yoj clno;
run;

/* Mirem el percentatge d'impagaments segons el motiu del préstec i la professió */
proc freq data=bad2;
    tables (reason job)*bad / nocol nopercent;
run;


/* ----------------------------------------------------------------------------
   2. MODELITZACIÓ ESTADÍSTICA TRADICIONAL
   ---------------------------------------------------------------------------- */

/* 2.1 Anàlisi secundària: què influeix en l'import del préstec demanat (LOAN)? */
proc glm data=bad2;
    class reason job;
    model loan = reason job mortdue yoj clage / solution;
run;
quit;

/* 2.2 Anàlisi secundària: quins perfils acumulen més incidències greus (DEROG)?
   (Nota: Poisson només accepta valors >= 0, així que exclou sol els -1) */
proc genmod data=bad2;
    class reason job;
    model derog = reason job mortdue yoj clage / dist=poisson;
    lsmeans reason / ilink;
run;
quit;

/* 2.3 MODEL PRINCIPAL: Regressió Logística per predir l'impagament (BAD = 1)
   Exportem els resultats principals en un document RTF */
ods rtf file="results/bad_results.rtf" style=htmlblue;

proc logistic data=bad2 plots=ROC;
    class reason job / param=ref;
    model bad (event="1") = reason job mortdue loan value yoj clage debtinc derog delinq
                            debtinc*derog debtinc*delinq derog*delinq / ctable;
    output out=bad_scored predicted=predicted;
    ods rtf select association ParameterEstimates ROCCurve;
    lsmeans reason / ilink;
run;

/* Calculem les probabilitats mitjanes ajustades per motiu del préstec (REASON) */
proc logistic data=bad2;
    class reason job / param=glm;
    model bad (event="1") = reason job mortdue loan value yoj clage debtinc derog delinq
                            debtinc*derog debtinc*delinq derog*delinq;
    lsmeans reason / ilink;
    ods select LSMeans;
run;

ods rtf close;

/* 2.4 Gràfics del model logístic per incloure a l'informe */

/* Primer extraiem les dades de les corbes d'interacció DEBTINC x DELINQ */
proc logistic data=bad2;
    class reason job / param=ref;
    model bad (event="1") = reason job mortdue loan value yoj clage debtinc derog delinq
                            debtinc*derog debtinc*delinq derog*delinq;
    effectplot slicefit(x=debtinc sliceby=delinq=(0 1 2 3)) / noobs;
    ods output SliceFitPlot=curvas;
run;

/* Guardem el gràfic 1: evolució de la probabilitat d'impagament segons deute i mora */
ods listing gpath="results" image_dpi=300;
ods graphics on / reset=all imagename="grafic_logistica" imagefmt=png;
proc sgplot data=curvas;
    styleattrs datacontrastcolors=(blue green darkorange red);
    series x=_xcont1 y=_predicted / group=_group lineattrs=(thickness=3);
    xaxis label="DEBTINC" min=10 max=100;
    yaxis label="Probabilitat" min=0 max=1;
    keylegend / title="DELINQ";
run;
ods listing close;

/* Guardem el gràfic 2: distribució de probabilitats (bons vs. dolents) i punts de tall */
ods listing gpath="results" image_dpi=300;
ods graphics on / reset=all imagename="grafic_debtinc" imagefmt=png;
proc sgplot data=bad_scored;
    histogram predicted / group=bad transparency=0.45 binwidth=0.05;
    refline 0.20 0.50 / axis=x lineattrs=(pattern=dash thickness=2 color=black)
                        label=("Tall 0,20" "Tall 0,50");
    xaxis label="Probabilitat estimada d'impagament" values=(0 to 1 by 0.1);
    yaxis label="Percentatge d'operacions";
run;
ods listing close;


/* ----------------------------------------------------------------------------
   3. ALGORISMES DE MACHINE LEARNING (CLASSIFICACIÓ)
   ---------------------------------------------------------------------------- */

/* Esborrem taules temporals antigues abans de recalcular els models */
proc datasets lib=work nolist;
    delete bad_tree_scored bad_nn_scored bad_knn_scored roc_all;
quit;

/* 3.1 Arbre de Classificació: hi posem totes les variables, les banderes MNAR i les ràtios.
   Incloem id_cli per poder reordenar les files abans de fer la comparativa ROC. */
proc hpsplit data=bad2 seed=12345 maxdepth=8 minleafsize=20 plots=none;
    id id_cli;
    class bad reason job
          flag_value_miss flag_debtinc_miss flag_derog_miss flag_job_miss;
    model bad(event="1") =
          /* Variables originals */
          debtinc clage delinq derog ninq
          loan mortdue value yoj clno reason job
          /* Indicadors de valors nuls (senyal MNAR) */
          flag_value_miss flag_debtinc_miss flag_derog_miss flag_job_miss
          /* Ràtios financeres creades */
          LTV EQUITY RATIO_DELINQ TOTAL_BAD_HIST;
    grow entropy;
    prune costcomplexity;
    score out=bad_tree_scored;
run;

/* Avaluem l'AUC de l'arbre (sense dibuixar gràfic individual) */
proc logistic data=bad_tree_scored;
    model bad(event="1") = P_BAD1;
run;

/* 3.2 Xarxa Neuronal (Perceptró Multicapa amb 7 neurones ocultes) */
proc hpneural data=bad2;
    id id_cli bad;
    architecture MLP;
    target bad / level=nom;
    input debtinc loan mortdue delinq derog / level=int;
    input reason / level=nom;
    hidden 7;
    train;
    score out=bad_nn_scored;
run;

/* Avaluem l'AUC de la xarxa neuronal */
proc logistic data=bad_nn_scored;
    model bad(event="1") = P_BAD1;
run;

/* 3.3 K-Nearest Neighbours (KNN amb k=3 veïns) i validació creuada leave-one-out */
proc discrim data=bad2 out=bad_knn_scored
             method=NPAR k=3 crossvalidate;
    class bad;
    var debtinc loan mortdue delinq derog;
run;

/* Avaluem l'AUC del KNN (resubstitució) */
proc logistic data=bad_knn_scored;
    model bad(event="1") = '1'n;
run;

/* 3.4 Ordenem les 4 taules per id_cli i juntem les prediccions per al gràfic ROC conjunt */
proc sort data=bad_scored;      by id_cli; run;
proc sort data=bad_tree_scored; by id_cli; run;
proc sort data=bad_nn_scored;   by id_cli; run;
proc sort data=bad_knn_scored;  by id_cli; run;

data roc_all;
    merge bad_scored(keep=id_cli bad predicted rename=(predicted=Logistica))
          bad_tree_scored(keep=id_cli P_BAD1 rename=(P_BAD1=Arbre))
          bad_nn_scored(keep=id_cli P_BAD1 rename=(P_BAD1=Xarxa_Neuronal))
          bad_knn_scored(keep=id_cli '1'n rename=('1'n=KNN_k3));
    by id_cli;
run;

/* Guardem ÚNICAMENT el gràfic combinat (ROCOverlay) com a grafic_ROC.png */
ods listing gpath="results" image_dpi=300;
ods listing select ROCOverlay;
ods graphics on / reset=all imagename="grafic_ROC" imagefmt=png;
proc logistic data=roc_all plots(only)=roc;
    model bad(event="1") = Logistica Arbre Xarxa_Neuronal KNN_k3 / nofit;
    roc "Regressió Logística" Logistica;
    roc "Arbre Classificació" Arbre;
    roc "Xarxa Neuronal (MLP)" Xarxa_Neuronal;
    roc "KNN (k=3)"           KNN_k3;
    roccontrast;
run;
ods listing close;


/* ----------------------------------------------------------------------------
   4. APRENENTATGE NO SUPERVISAT (SEGMENTACIÓ DE CLIENTS)
   ---------------------------------------------------------------------------- */

/* 4.1 Reduïm les 8 variables numèriques en components principals estandarditzats (std)
   sense mirar la variable BAD, per treure redundàncies entre variables */
proc princomp data=bad2 out=bad_pca std;
    var value loan mortdue clage ninq debtinc derog delinq;
run;

/* 4.2 Agrupem els clients amb K-Means sobre els 3 primers components (provem 3 i 4 grups) */
proc fastclus maxclusters=3 data=bad_pca out=bad_clusters_3;
    var prin1 prin2 prin3;
run;

proc fastclus maxclusters=4 data=bad_pca out=bad_clusters_4;
    var prin1 prin2 prin3;
run;

/* 4.3 Mirem les mitjanes reals de cada clúster i la seva taxa de morositat (BAD) */
proc means data=bad_clusters_3;
    class cluster;
    var value loan mortdue clage ninq debtinc derog delinq bad;
run;

/* 4.4 Dibuixem el mapa dels 3 segments sobre els eixos Prin2 i Prin3 */
ods listing gpath="results" image_dpi=300;
ods graphics on / reset=all imagename="grafic_clusters" imagefmt=png;
proc sgplot data=bad_clusters_3;
    styleattrs datacontrastcolors=(darkorange crimson steelblue)
               datasymbols=(trianglefilled diamondfilled circlefilled);
    scatter x=prin2 y=prin3 / group=cluster transparency=0.35
                              markerattrs=(size=6) name="clusters";
    refline 0 / axis=x lineattrs=(pattern=dash color=gray);
    refline 0 / axis=y lineattrs=(pattern=dash color=gray);
    xaxis label="Comp. Principal 2: Deteriorament creditici i endeutament (Prin2)" grid;
    yaxis label="Comp. Principal 3: Antiguitat vs. consultes recents (Prin3)" grid;
    keylegend "clusters" / title="Segment (K-Means):" position=topleft location=inside opaque;
    title "Segmentació de clients (k = 3) en l'espai de Components Principals";
run;
ods listing close;
