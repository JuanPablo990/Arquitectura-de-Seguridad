# Arquitectura de Seguridad — Taller Spring Boot Seguro

**Autor:** Juan Pablo  
**Fecha:** Marzo 2026  
**Materia:** AREM — Arquitectura Empresarial

---

## Descripción

Aplicación web segura construida con **Spring Boot** que demuestra:

- ✅ Comunicación **HTTPS/TLS** con certificados PKCS12 (KeyStore)
- ✅ **Login** con contraseña almacenada como hash **BCrypt**
- ✅ Endpoints REST protegidos con **Spring Security**
- ✅ Comunicación segura **server-to-server** con TrustStore
- ✅ Configuración **12-factor app** (puerto, contraseñas desde variables de entorno)
- ✅ Cliente **HTML + JavaScript asíncrono** servido sobre HTTPS

---

## Arquitectura

```
Browser
   │
   │ HTTPS (TLS / Let's Encrypt)
   ▼
┌─────────────────────────┐
│  Servidor 1 – Apache    │
│  EC2 #1 – Puerto 443    │
│  index.html + JS client │
└───────────┬─────────────┘
            │ HTTPS (TLS / Self-signed cert)
            │ fetch() asíncrono
            ▼
┌─────────────────────────┐
│  Servidor 2 – Spring    │
│  EC2 #2 – Puerto 5000   │
│  /login  → BCrypt auth  │
│  /hello  → REST (auth)  │
│  ecikeystore.p12        │
└─────────────────────────┘
```

---

## Cómo Ejecutar Localmente

### 1. Pre-requisitos
- Java 17+
- Maven 3.8+
- `keytool` (incluido con el JDK)

### 2. Generar el KeyStore y TrustStore

```bash
# En Git Bash / WSL / Linux terminal
chmod +x generate-keystore.sh
./generate-keystore.sh
```

> Cuando `keytool` pida **"First and last name"**, escribe: **`localhost`**
> 
> Usa `123456` como contraseña del keystore para desarrollo local.

### 3. Configurar variables de entorno (opcional)

```bash
export PORT=5000
export KEY_STORE_PASSWORD=123456
export APP_PASSWORD=secret          # contraseña del usuario "admin"
export TRUST_STORE_PASSWORD=567890  # contraseña del TrustStore
```

### 4. Compilar y ejecutar

```bash
mvn clean package
mvn spring-boot:run
```

### 5. Probar

```bash
# Endpoint público (autenticado)
curl -k https://localhost:5000/hello -u admin:secret

# Login vía JSON
curl -k -X POST https://localhost:5000/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"secret"}'

# Abrir el cliente en el browser
open https://localhost:5000/
```

---

## Generar el KeyStore manualmente (comandos del tutorial)

```bash
# 1. Generar par de llaves RSA + certificado auto-firmado
keytool -genkeypair -alias ecikeypair -keyalg RSA -keysize 2048 \
  -storetype PKCS12 -keystore ecikeystore.p12 -validity 3650

# 2. Exportar el certificado
keytool -export -keystore ./ecikeystore.p12 -alias ecikeypair -file ecicert.cer

# 3. Importar al TrustStore (para SecureUrlReader)
keytool -import -file ./ecicert.cer -alias firstCA -keystore myTrustStore
```

---

## Despliegue en AWS

### EC2 #1 — Apache (Servidor 1)
```bash
sudo yum install -y httpd mod_ssl
sudo systemctl enable httpd && sudo systemctl start httpd
# Instalar certbot para Let's Encrypt
sudo yum install -y certbot python3-certbot-apache
sudo certbot --apache -d <tu-dominio.com>
# Copiar index.html al directorio Apache
sudo cp src/main/resources/static/index.html /var/www/html/
```

### EC2 #2 — Spring Boot (Servidor 2)
```bash
# Instalar JDK 17
sudo yum install -y java-17-amazon-corretto
# Copiar el JAR
scp target/secureweb-1.0-SNAPSHOT.jar ec2-user@<EC2-IP>:~/
# Ejecutar con variables de entorno
PORT=5000 KEY_STORE_PASSWORD=<pass> APP_PASSWORD=<pass> \
  java -jar secureweb-1.0-SNAPSHOT.jar
```

> En la variable `BACKEND_URL` del `index.html`, actualiza la IP del EC2 #2 antes de copiar a Apache.

---

## Seguridad Implementada

| Mecanismo | Detalle |
|-----------|---------|
| TLS/HTTPS | Certificado PKCS12 generado con `keytool` |
| BCrypt | Contraseñas hasheadas con factor de coste 10 |
| Spring Security | Rutas protegidas, sesión stateless |
| 12-factor | Puerto, contraseñas y credenciales desde variables de entorno |
| TrustStore | Comunicación server-to-server segura con certificados propios |

---

## Capturas / Evidencia

> *(Agregar screenshots del browser mostrando el candado HTTPS y la aplicación corriendo en AWS)*

---

## Video Demo

> *(Enlace al video demostrando el despliegue en AWS)*