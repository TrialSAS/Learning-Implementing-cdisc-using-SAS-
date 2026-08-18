/* cap input rows for the captured run */
options obs=100;

/* Original script pointed at a hardcoded Windows path
   (D:\SASShare\Data\github\...\Program); redirected to a local
   writable libname so the script runs unmodified elsewhere. */
libname source (work);
