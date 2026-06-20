# 🚀 Desplegar wisdowl.com — pasos

> El código ya está listo y commiteado. Faltan 2 cosas que necesitan TU mano:
> crear el repo en GitHub y los pasos con `sudo` en la Orange Pi.
> Patrón idéntico al de Como la Seda.

---

## A. Crear el repo en GitHub  (TÚ)

No tienes `gh` CLI, así que el repo lo creas a mano:

1. Ve a GitHub → **New repository**.
2. Nombre: `wisdowl-web` · en la org **alejandrodiazfuentes01-web** (la misma de Como la Seda).
3. **Vacío** (sin README, sin .gitignore, sin licencia).
4. Avísame y **yo hago el push** — o lo haces tú con el paso B.

*(Alternativa: instala y autentica `gh` y yo creo el repo + push de un tirón.)*

---

## B. Subir el código  (yo, o tú)

```bash
cd /home/reedus/wisdowl-web
git remote add origin git@github.com:alejandrodiazfuentes01-web/wisdowl-web.git
git branch -M master
git push -u origin master
```

---

## C. En la Orange Pi  (TÚ — entra por SSH)

```bash
ssh -i ~/.ssh/nextcloud_key orangepi@10.10.0.34
```

**1) Clonar el repo** (el Pi ya tiene acceso a esa org porque ya hace pull de Como la Seda):
```bash
git clone git@github.com:alejandrodiazfuentes01-web/wisdowl-web.git /home/orangepi/wisdowl-web
```

**2) nginx** (necesita sudo):
```bash
sudo cp /home/orangepi/wisdowl-web/deploy/nginx-wisdowl.conf /etc/nginx/sites-available/wisdowl
sudo ln -s /etc/nginx/sites-available/wisdowl /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
```

**3) Cron de auto-deploy** (no necesita sudo):
```bash
cp /home/orangepi/wisdowl-web/deploy/deploy-wisdowl.sh /home/orangepi/deploy-wisdowl.sh
chmod +x /home/orangepi/deploy-wisdowl.sh
( crontab -l 2>/dev/null; echo "*/5 * * * * /home/orangepi/deploy-wisdowl.sh" ) | crontab -
```

**4) Cloudflare Tunnel — exponer wisdowl.com** (necesita sudo):
   Edita la config del túnel (mira dónde está: `/etc/cloudflared/config.yml` o `~/.cloudflared/config.yml`)
   y añade estas reglas ANTES del catch-all `- service: http_status:404`:
```yaml
  - hostname: wisdowl.com
    service: http://localhost:80
  - hostname: www.wisdowl.com
    service: http://localhost:80
```
   Crea el DNS en Cloudflare (sustituye NOMBRE_TUNEL por el de tu túnel — `cloudflared tunnel list` lo muestra):
```bash
cloudflared tunnel route dns NOMBRE_TUNEL wisdowl.com
cloudflared tunnel route dns NOMBRE_TUNEL www.wisdowl.com
sudo systemctl restart cloudflared
```

---

## D. Comprobar

```bash
curl -I https://wisdowl.com        # debe dar 200
```
Y ábrela en el navegador: revisa que las fuentes cargan y el diseño se ve bien.

---

## Notas
- **Fuentes autoalojadas** → no dependen de Google, la CSP estricta no las bloquea.
- Si algún día añades pixel/analytics/fuente externa, hay que abrirlo en la CSP del `nginx-wisdowl.conf` o el navegador lo bloquea (curl NO lo detecta).
- Flujo futuro de cambios: editar en local → `git push` → en ≤5 min el Pi hace pull solo.
