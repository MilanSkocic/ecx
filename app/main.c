//======================================================================
// APPLICATION
//======================================================================
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <stdbool.h>
#include <ctype.h>
#include <math.h>
#include "ecx.h"

#define VERSION_SIZE 256

#define ERR_MSG_SIZE                  256
#define ERR_GLOBAL_FLAGS              1
#define ERR_NUMBER                    2

//**********************************************************************
// STRUCT OPTION_T
//**********************************************************************
//{{{
struct option_t {
    char *s; 
    char *l; 
    char *arg; 
    char *help;
};
//**********************************************************************
//}}}

//**********************************************************************
// STRUCT COMMAND_T
//**********************************************************************
//{{{
struct command_t {
    char *cmd; 
    char *description;
};
//}}}
//**********************************************************************


//----------------------------------------------------------------------
// STATIC VARIABLES
//----------------------------------------------------------------------
//{{{
static const double T_KELVIN = 273.15;

static struct option_t options_main[]={
{"-u", "--usage",   NULL,        "Show usage text and exit."},
{"-v", "--version", NULL,        "Show version information and exit."},
{"-h", "--help ",   NULL,        "Show help text and exit."},
{NULL, NULL,        NULL,        NULL} };
    
static struct option_t options_kte[]={
{"-m", "--mV",         NULL,        "kT/e in mV (default)."},
{"-V", "--Volt",       NULL,        "kT/e in V."},
{"-H", "--no-headers", NULL,        "Do not show headers."},
{"-u", "--usage",      NULL,        "Show usage text and exit."},
{"-v", "--version",    NULL,        "Show version information and exit."},
{"-h", "--help ",      NULL,        "Show help text and exit."},
{NULL, NULL,           NULL,        NULL} };

static struct option_t options_q2c[]={
{"-m", "--micro",      NULL,        "Scale Q and C by 10^6."},
{"-H", "--no-headers", NULL,        "Do not show headers."},
{"-u", "--usage",      NULL,        "Show usage text and exit."},
{"-v", "--version",    NULL,        "Show version information and exit."},
{"-h", "--help ",      NULL,        "Show help text and exit."},
{NULL, NULL,           NULL,        NULL} };

static struct command_t commands[] = {
{"kte",    "compute the thermal voltage kT/e or RT/F in mV."},
{"q2c",    "compute the effective capacitance in F from CPE parameters Q and a."},
{NULL,     NULL}
};
//}}}
//----------------------------------------------------------------------

//----------------------------------------------------------------------
// FUNCTION: PRINT_OPTIONS()
//----------------------------------------------------------------------
//{{{
static void print_options(struct option_t *options){
    int i=0;
    char buf[64];
    while(options[i].s != NULL){
        buf[0] = '\0';
        strcat(buf, options[i].s);
        if(options[i].l != NULL){
            strcat(buf, ", ");
            strcat(buf, options[i].l);
        }
        if(options[i].arg != NULL){
            strcat(buf, " ");
            strcat(buf, options[i].arg);
        }
        printf("  %-24s", buf);
        printf("%-s\n", options[i].help);
        i++;
    }
}
//}}}
//----------------------------------------------------------------------

//----------------------------------------------------------------------
// FUNCTION: VERSION_TEXT()
//----------------------------------------------------------------------
//{{{
static void version_text(){
    char v[VERSION_SIZE];
    strcpy(v, "ecx ");
    strcat(v, ecx_version());
    strcat(v, "\n\n");
    strcat(v, "Copyright (c) 2022-2027 Milan Skocic\n");
    strcat(v, "License MIT\n");
    strcat(v, "\n");
    strcat(v, "Written by Milan Skocic\n");
    printf("%s", v);
}
//}}}
//----------------------------------------------------------------------

//----------------------------------------------------------------------
// FUNCTION: USAGE_TEXT_MAIN()
//           USAGE_TEXT_KTE()
//           USAGE_TEXT_Q2C()
//----------------------------------------------------------------------
//{{{
static void usage_text_main(int info){
    printf("%s\n", "Usage: ecx [OPTION]... | COMMAND [OPTION]... [ARG]...");
    if(info){
        printf("Try \'ecx -h|--help\' for more information.\n");
    }
}
static void usage_text_kte(int info){
    printf("%s\n", "Usage: ecx kte [OPTION]... TEMPERATURE...");
    if(info){
        printf("Try \'ecx kte -h|--help\' for more information.\n");
    }
}
static void usage_text_q2c(int info){
    printf("%s\n", "Usage: ecx q2c [OPTION]... Q a R Re wmax...");
    if(info){
        printf("Try \'ecx q2c -h|--help\' for more information.\n");
    }
}
//}}}
//----------------------------------------------------------------------

//----------------------------------------------------------------------
// FUNCTION: HELP_TEXT_MAIN()
//           HELP_TEXT_KTE()
//           HELP_TEXT_Q2C()
//----------------------------------------------------------------------
//{{{
static void help_text_main(){
    struct command_t *cmd;

    usage_text_main(0);
    cmd = &commands[0];
    
    printf("%s\n", "ecx - electrochemistry: EIS, TAFEL, BUTLER-VOLMER, PEC.");
    printf("%s\n", "");
    print_options(&options_main[0]);
    printf("%s\n", "");

    printf("%-72s\n", "COMMANDS: ");
    while(cmd->cmd != NULL){
        printf("  %-20s%-52s\n", cmd->cmd, cmd->description);
        cmd++;
    }
}
static void help_text_kte(){
    struct command_t *cmd;

    usage_text_kte(0);
    cmd = &commands[0];

    printf("ecx %-s - %-s\n", cmd->cmd, cmd->description);
    printf("%s\n", "");
    print_options(&options_kte[0]);
    printf("%s\n", "");
}
static void help_text_q2c(){
    struct command_t *cmd;

    char doc[] =
"Three methods are possible:\n"
"  - Surface Time-Constant Distribution    Brug.   \n"
"  - Normal Time-Constant Distribution     Hsu and Mansfeld.    \n"
"  - Peak angular frequency                Hsu and Mansfeld.\n"
"\n"
"The mathematical formulas are:\n"
"  - Surface Time-Constant Distribution   C = Q^(1/a)*[(R*Re)/(R+Re)]^[(1-a)/a]\n"
"  - Normal Time-Constant Distribution    C = Q^(1/a)*R^[(1-a)/a]\n"
"  - Peak angular frequency               C = Q * wmax^(a-1)\n"
"\n"
"Set multiple quintuplet {Q a R Re wmax} and the used method \n"
"depends on the values of R, Re and wmax as shown in the table.\n"
"-----------------------------------------------------------------------\n"
" Method                               R /Ohm   Re /Ohm  wmax /s^-1     \n"
"-----------------------------------------------------------------------\n"
" Surface Time-Constant Distribution   >0.0     > 0.0    <=0.0\n"
" Normal Time-Constant Distribution    >0.0     <=0.0    <=0.0\n"
" Peak angular frequency               <=0.0    <=0.0    > 0.0\n"
"-----------------------------------------------------------------------\n"
;
    usage_text_q2c(0);
    cmd = &commands[1];
    printf("ecx %-s - %-s\n", cmd->cmd, cmd->description);
    printf("%s\n", "");
    printf("%s\n", doc);
    printf("%s\n", "");
    print_options(&options_q2c[0]);
    printf("%s\n", "");
}
//}}}
//----------------------------------------------------------------------

//----------------------------------------------------------------------
// FUNCTION: LONG2SHORT()
//----------------------------------------------------------------------
//{{{
static char *long2short(char *option, struct option_t *options){
    int i=0;
    if(option==NULL){return NULL;}
    if(strlen(option)<3){return option;}
    if(!((option[0]=='-') && (option[1]=='-'))){return option;}

    while(options[i].s!=NULL){
        if(strcmp(option, options[i].l)==0){return options[i].s;}
        else{i++;}
    }
    return option;
}
//}}}
//----------------------------------------------------------------------

//----------------------------------------------------------------------
// FUNCTION: CMD_MAIN()
//----------------------------------------------------------------------
//{{{
static void cmd_main(int argc, char **argv, int *ierr, char *errmsg){
    int opt;
    int i;
    char *s;
    struct option_t *options;

    options = &options_main[0];
    for(i=1;i<argc;i++){
        s = long2short(argv[i], options);
        if(s!=NULL){argv[i]=s;}
    }

    while ((opt = getopt(argc, argv, "+:uvh")) != -1) {
        switch (opt) {
            case 'v':
                version_text();
                return;
                break;
            case 'u':
                usage_text_main(1);
                return;
                break;
            case 'h':
                help_text_main();
                return;
                break;
            case ':': 
                fprintf(stderr, "Option needs a value.\n"); 
                return;
                break; 
            case '?': 
                fprintf(stderr, "Unknown option: %c\n", opt);
                return;
                break;
        }
    }
    if (optind < argc) {
        *ierr = ERR_GLOBAL_FLAGS;
        snprintf(errmsg, ERR_MSG_SIZE, "Command cannot be combined with global flags.", argv[optind]);
    }
    return;
}
//}}}
//----------------------------------------------------------------------


static void cmd_kte(int argc, char **argv, int *ierr, char *errmsg){
//{{{
    int iopt;
    int i;
    char *s;
    unsigned char c;
    double kte;
    double T;
    double coef;
    struct option_t *options;
    bool fheaders;

    optind = 1;
#if defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__) || defined(__NetBSD__)
    optreset = 1;
#endif

    options = &options_kte[0];
    for(i=1;i<argc;i++){
        if (strcmp(argv[i], "--") == 0) {break;} 
        s = long2short(argv[i], options);
        if(s!=NULL){argv[i]=s;}
    }
    
    coef = 1000.0;
    fheaders = true;
    while ((iopt = getopt(argc, argv, "+:mVHvuh")) != -1) {
        switch (iopt) {
            case 'V':
                coef = 1.0;
                break;
            case 'H':
                fheaders = false;
                break;
            case 'm':
                coef = 1000.0;
                break;
            case 'v':
                version_text();
                return;
                break;
            case 'u':
                usage_text_kte(1);
                return;
                break;
            case 'h':
                help_text_kte();
                return;
                break;
            case ':': 
                fprintf(stderr, "Option %c needs a value.\n", optopt); 
                return;
                break;
            case '?': 
                fprintf(stderr, "Unknown option: %c\n", optopt);
                return;
                break;
        }
    }

    // Check values.
    for(i=optind;i<argc;i++){
        s = argv[i];
        c = *s;
        while (c!='\0'){
            if((!isdigit(c)) && (c!='.') && (c!='-')){
                *ierr = ERR_NUMBER;
                snprintf(errmsg, ERR_MSG_SIZE, "%s is not a number.",argv[i]);
                return;
            }
            s++;
            c = *s;
        }
    }

    // Compute kT/e
    if(fheaders){ printf("%-16s%-16s%-24s\n", "T-degC", "kT/e-mV", "kT/e.ln(10)-mV.dec-1"); }
    for(i=optind;i<argc;i++){
        T = atof(argv[i]);
        ecx_kTe(&T, &kte, 1);
        printf("%-+16.2f%-+16.6f%-+16.6f\n", T, kte*coef, kte*coef*log(10));
    }
    return;
}//}}}

static void cmd_q2c(int argc, char **argv, int *ierr, char *errmsg){
//{{{
    int iopt;
    int i;
    char *s;
    unsigned char c;
    struct option_t *options;
    
    bool fheaders;
    bool fmicro;
    
    double scale;
    double Q;
    double a;
    double C;
    double p[3];

    optind = 1;
#if defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__) || defined(__NetBSD__)
    optreset = 1;
#endif

    options = &options_q2c[0];
    for(i=1;i<argc;i++){
        if (strcmp(argv[i], "--") == 0) {break;} 
        s = long2short(argv[i], options);
        if(s!=NULL){argv[i]=s;}
    }
    
    fheaders = true;
    fmicro = false;
    scale = 1.0;
    while ((iopt = getopt(argc, argv, "+:Hmvuh")) != -1) {
        switch (iopt) {
            case 'H':
                fheaders = false;
                break;
            case 'm':
                fmicro = true;
                scale = 1e6;
                break;
            case 'v':
                version_text();
                return;
                break;
            case 'u':
                usage_text_q2c(1);
                return;
                break;
            case 'h':
                help_text_q2c();
                return;
                break;
            case ':': 
                fprintf(stderr, "Option %c needs a value.\n", optopt); 
                return;
                break;
            case '?': 
                fprintf(stderr, "Unknown option: %c\n", optopt);
                return;
                break;
        }
    }

    // Check values.
    for(i=optind;i<argc;i++){
        s = argv[i];
        c = *s;
        while (c!='\0'){
            if((!isdigit(c)) && (c!='.') && (c!='-') && (c!='e') && (c!='d')){
                *ierr = ERR_NUMBER;
                snprintf(errmsg, ERR_MSG_SIZE, "%s is not a number.",argv[i]);
                return;
            }
            s++;
            c = *s;
        }
    }

    // Compute C.
    p[0] = 0.0;
    p[1] = 0.0;
    p[2] = 0.0;
    if(fheaders){ 
        if(fmicro==true){
            printf("%-16s%-16s%-16s\n", "Q-uOhm-1.s^a", "a-a.u.", "C-uF"); 
        }else{
            printf("%-16s%-16s%-16s\n", "Q-Ohm-1.s^a", "a-a.u.", "C-uF"); 
        }
    }
    
    for(i=optind;i<argc;i++){
        switch((i-optind)%5){
            case(0):
                Q = atof(argv[i]);
                break;
            case(1):
                a = atof(argv[i]);
                break;
            case(2):
                p[0] = atof(argv[i]);
                break;
            case(3):
                p[1] = atof(argv[i]);
                break;
            case(4):
                p[2] = atof(argv[i]);
                break;
        }
        if( (i>optind) && (((i-optind)%5)==4) ){
            ecx_Q2C(&Q, &a, p, &C, 
                    1, 3, 
                    ierr, errmsg, ERR_MSG_SIZE);
            if(*ierr==0){
                printf("%-+16.4g%-+16.6g%-+16.6g\n", Q*scale, a, C*scale);
            }
        }
    }
    return;
}//}}}

//----------------------------------------------------------------------
// FUNCTION: MAIN()
//----------------------------------------------------------------------
//{{{
int main(int argc, char **argv){

    int ierr;
    char errmsg[ERR_MSG_SIZE];
    
    snprintf(errmsg, ERR_MSG_SIZE, "");
    
    if(argc >= 2){
        if (argv[1][0] == '-') { 
            ierr = 0;
            cmd_main(argc, argv, &ierr, errmsg);
            if(ierr<0){
                printf("[Error %d] - %s\n", ierr, errmsg);
            }
        }

        // Shift arguments list by 1
        argc--;
        argv++;

        if (strcmp(argv[0], "kte") == 0) {
            ierr = 0;
            cmd_kte(argc, argv, &ierr, errmsg);
            if(ierr<0){
                printf("[Error %d] - %s\n", ierr, errmsg);
            }
        }
        if (strcmp(argv[0], "q2c") == 0) {
            ierr = 0;
            cmd_q2c(argc, argv, &ierr, errmsg);
            if(ierr!=0){
                printf("[Error %d] - %s\n", ierr, errmsg);
            }
        }
    }

    return EXIT_SUCCESS;
}
//}}}
//----------------------------------------------------------------------
