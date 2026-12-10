# LibreChat su OneBit — starter BYOK

Pacchetto minimale per distribuire LibreChat su OneBit usando l'immagine ufficiale precompilata `ghcr.io/librechat-ai/librechat:v0.8.9`.

## Cosa include

- `Dockerfile`: usa l'immagine ufficiale precompilata e mantiene il comando di avvio upstream.
- `librechat.yaml`: attiva BYOK per OpenRouter, Mistral, DeepSeek, xAI, Perplexity e NVIDIA NIM; abilita i pulsanti login Google; disattiva la funzione di file search che richiede il servizio RAG separato.
- `.env.example`: elenco delle variabili da inserire manualmente nella scheda Environment di OneBit. Non contiene segreti reali.

Gli endpoint nativi OpenAI, Anthropic e Google sono impostati su `user_provided`. OpenRouter usa `models.fetch: true` per recuperare dinamicamente il catalogo. Mistral ha il fetch documentato; DeepSeek, xAI e Perplexity usano gli elenchi di modelli documentati e vanno aggiornati quando i rispettivi provider cambiano gli ID.

## Importazione su GitHub e OneBit

1. Crea un nuovo repository GitHub vuoto, ad esempio `librechat-onebit`.
2. Carica nella root i file `Dockerfile`, `librechat.yaml` e `.env.example` contenuti in questo pacchetto. Non caricare mai un `.env` con credenziali reali.
3. In OneBit, scegli **Add app → GitHub account** e importa quel repository.
4. Apri **Build settings**: deve rilevare il Dockerfile; imposta la porta applicativa su `3080` se OneBit te la chiede.
5. Prima del primo deploy, configura il database MongoDB e le variabili Environment.

## Database

LibreChat richiede MongoDB. Su OneBit, MongoDB gestito è incluso nei piani Hobby ed Enterprise. Su Free/Starter si può usare MongoDB Atlas; il piano Atlas gratuito è adatto a una prova personale, ma non equivale a un database con backup/SLA.

Con Atlas:
1. Crea un cluster Free/Shared e un utente database con password lunga e casuale.
2. In Network Access autorizza l'uscita OneBit. Se non hai un IP egress statico, la guida LibreChat per Atlas mostra `0.0.0.0/0`; questo rende l'endpoint raggiungibile da qualsiasi IP e quindi va compensato con password forte, utente dedicato e privilegi minimi.
3. Copia la URI `mongodb+srv://...`, sostituisci username/password, codifica in URL i caratteri speciali e usa il database `LibreChat`.
4. Salvala in OneBit come `MONGO_URI`, mai nel repository.

## Variabili obbligatorie

Inserisci in OneBit i valori presenti in `.env.example`, sostituendo tutti i placeholder. I valori `CREDS_KEY`, `CREDS_IV`, `JWT_SECRET` e `JWT_REFRESH_SECRET` devono essere generati una volta, unici e mantenuti stabili nel tempo.

PowerShell (Node.js installato):

```powershell
node -e "const c=require('crypto'); console.log('CREDS_KEY='+c.randomBytes(32).toString('hex')); console.log('CREDS_IV='+c.randomBytes(16).toString('hex')); console.log('JWT_SECRET='+c.randomBytes(32).toString('hex')); console.log('JWT_REFRESH_SECRET='+c.randomBytes(32).toString('hex'))"
```

Copia i quattro valori direttamente in OneBit Environment. Conservali in un password manager o in un archivio sicuro. Se li perdi o li cambi, le credenziali cifrate e/o le sessioni già create potrebbero non essere più leggibili.

## Dominio e Google Login

Il dominio già usato da Zola (`livelybreeze-82e9c.app.onebit.ng`) non viene riutilizzato: crea una nuova app OneBit e usa il nuovo URL che OneBit assegnerà a LibreChat.

Dopo il primo deploy e dopo aver ottenuto il dominio:
- `DOMAIN_CLIENT=https://NUOVO-DOMINIO-LIBRECHAT`
- `DOMAIN_SERVER=https://NUOVO-DOMINIO-LIBRECHAT`
- Google Cloud → OAuth Client → Authorized JavaScript origins: `https://NUOVO-DOMINIO-LIBRECHAT`
- Google Cloud → OAuth Client → Authorized redirect URI: `https://NUOVO-DOMINIO-LIBRECHAT/oauth/google/callback`
- OneBit Environment: `GOOGLE_CALLBACK_URL=/oauth/google/callback`, `GOOGLE_CLIENT_ID` e `GOOGLE_CLIENT_SECRET`.

Puoi aggiungere il nuovo callback allo stesso client Google già creato per Zola; non cancellare quello di Zola finché Zola è ancora in uso.

## Primo accesso e sicurezza

1. Apri il nuovo dominio e crea per primo un account email/password: in una nuova installazione single-tenant, LibreChat assegna il ruolo ADMIN al primo account registrato.
2. Prova il login Google e verifica una conversazione prima di aprire la registrazione ad altre persone.
3. Se l'istanza sarà solo personale, dopo aver creato l'admin imposta `ALLOW_REGISTRATION=false` e `ALLOW_SOCIAL_REGISTRATION=false` in OneBit Environment e redeploya.
4. Inserisci le tue chiavi personali da Settings → Data & Privacy → API keys oppure dalla configurazione dell'endpoint. Non inserirle nel repository o in chat.

## Limiti consapevoli del primo deploy

- Per contenere la complessità il pacchetto non avvia Meilisearch e RAG API. Chat, login, cronologia e provider BYOK sono lo scopo iniziale; la ricerca avanzata nei file può essere aggiunta in una seconda fase.
- Gli upload su storage locale potrebbero non sopravvivere a ricreazioni del container se OneBit non fornisce un volume persistente per il servizio. Per file importanti, configurare poi object storage S3 compatibile.
- OneBit Free/Starter offre 1 GB RAM; LibreChat documenta 1 GB RAM e 1 vCPU come minimo. È quindi una prova al limite delle risorse. Hobby offre più memoria e database gestito.
- Il tag immagine è fissato a `v0.8.9` per riproducibilità. Per aggiornare, cambia esplicitamente il tag nel Dockerfile dopo aver controllato le note di release.

## Riferimenti ufficiali

- https://github.com/LibreChat-AI/LibreChat
- https://www.librechat.ai/docs/configuration/dotenv
- https://www.librechat.ai/docs/configuration/librechat_yaml/ai_endpoints/openrouter
- https://www.librechat.ai/docs/configuration/authentication/OAuth2-OIDC/google
- https://docs.onebit.ng/docs/deploying/build-and-frameworks
- https://docs.onebit.ng/docs/databases/mongodb
- https://docs.onebit.ng/docs/concepts/plans-and-quotas
