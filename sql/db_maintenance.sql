VACUUM ANALYSE  did.t_didsonfiles_dsf;
VACUUM ANALYSE  did.t_didsonread_dsr;
VACUUM ANALYSE  did.t_didsonreadresult_drr;
VACUUM ANALYSE  did.t_poissonfile_psf;
VACUUM ANALYSE  did.t_env_env;
REINDEX TABLE CONCURRENTLY did.t_didsonfiles_dsf;
REINDEX TABLE CONCURRENTLY did.t_didsonread_dsr;
REINDEX TABLE CONCURRENTLY did.t_poissonfile_psf;
REINDEX TABLE CONCURRENTLY  did.t_env_env;

