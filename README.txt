Patch per a3273/librechat-onebit

Il repository esistente contiene già Dockerfile e librechat.yaml. NVIDIA NIM è già definito nel file librechat.yaml come endpoint custom BYOK.

Questi due file correggono i nomi errati:
- Caricare .gitignore nella root (il file attuale chiamato "download" contieneva il testo di .gitignore).
- Caricare .env.example nella root (il file attuale si chiama "env.example").
- Dopo aver caricato e verificato i nuovi file, eliminare i vecchi file "download" e "env.example" dal repository.

Non caricare alcun file .env con credenziali reali. Le variabili vere vanno impostate esclusivamente in OneBit > Environment.

La configurazione del provider NVIDIA è già in librechat.yaml:
- name: NVIDIA
- apiKey: user_provided
- baseURL: https://integrate.api.nvidia.com/v1
- model: nvidia/nemotron-3.5-lightning-30b-a3b
- models.fetch: true

Il catalogo NVIDIA e il modello sono verificabili nel catalogo ufficiale NVIDIA Build: https://build.nvidia.com/nvidia/nemotron-3.5-lightning-30b-a3b
