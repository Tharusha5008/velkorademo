# Velkora Central and ServiceRail demo on Render (free)

Keep this repository PRIVATE. Invented data only.

Two services share one database: velkora-servicerail and velkora-central.

1. Upload everything here to the GitHub repository, replacing the old files.
2. In Render, open the Blueprint and press Manual sync.
3. Open velkora-central > Environment. Add CENTRAL_OWNER_NAME and CENTRAL_OWNER_EMAIL, then save and deploy.
4. In the velkora-central logs, open the /welcome# link once, within 48 hours. Choose a password and scan the code with an authenticator app.
5. In the velkora-servicerail logs, wait for "ServiceRail now accepts requests of this Velkora Central."

To show it: open ServiceRail first (it may be asleep), then Central.

Limits of the free plan: services sleep after 15 minutes; the database expires 30 days after creation; uploaded files are lost at restart;
Central makes no backups here.
