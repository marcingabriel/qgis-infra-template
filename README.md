![Logo](https://github.com/qwc-services/qwc-docker/blob/master/volumes/qwc2/assets/img/qwc-logo.svg?raw=true) Docker QWC Custom + FileBrowser
==================================

# 📘 QGIS Web Stack (QWC2)

Documentação Técnica + Tutorial de Uso para Cliente

## 1. Visão Geral

Esta aplicação disponibiliza **publicação automática de projetos QGIS na Web**, utilizando **QGIS Server + QWC2 + FileBrowser**, com:

* Upload via interface web (FileBrowser)
* Detecção automática de projetos
* Conversão segura de `.qgz` para `.qgs`
* Unzip automatizado
* Controle de permissões por usuário/grupo
* Persistência de dados
* Frontend customizado
---

## 2. Arquitetura Geral

Componentes principais:

* **QGIS Desktop** – Criação dos mapas
* **FileBrowser** – Upload dos projetos
* **QGIS Automator** – Bot de automação (monitoramento + permissões + unzip)
* **QGIS Server** – Renderização dos mapas
* **QWC Config Generator** – Geração dinâmica de configuração
* **QWC Map Viewer** – Interface Web
* **QWC Admin GUI** – Gestão de usuários e permissões
* **PostgreSQL/PostGIS** – Persistência de dados

Fluxo resumido:

```
QGIS Desktop → FileBrowser → Automator → QGIS Server → QWC2
```

---

## 3. Estrutura de Pastas (Obrigatório)

### ❌ Estrutura incorreta (não usar)

```
/projects
├── mapa1.qgs
├── dados.shp
├── dados.dbf
├── mapa2.qgs
```

### ✅ Estrutura correta (por mapa/cliente)

```
/projects
├── mapa_mundi_v1/
│   ├── mapa_mundi_v1.qgs
│   ├── paises.shp
│   ├── paises.dbf
│   └── paises.shx
│
├── mapa_minas_gerais/
│   ├── mg_transporte.qgs
│   ├── rodovias.shp
│   └── cidades.gpkg
```

📌 **Regra de ouro:**

> O arquivo `.qgs` ou `.qgz` deve ficar **dentro da pasta do mapa**, junto com os dados.

---

## 4. Configuração Essencial no QGIS Desktop (PASSO MAIS IMPORTANTE)

Antes de subir qualquer projeto para o servidor:

### 4.1 Ativar Caminhos Relativos

1. Abra o projeto no **QGIS Desktop**
2. Vá em **Projeto → Propriedades → Geral**
3. Em **Salvar caminhos**, selecione **Relativo**
4. Salve o projeto **na mesma pasta dos dados**

### ❗ Por que isso é crítico?

* ❌ Caminho absoluto:

  ```
  C:/Users/Joao/Mapas/dados.shp
  ```

  → Não funciona no Docker

* ✅ Caminho relativo:

  ```
  ./dados.shp
  ```

  → Funciona em qualquer ambiente

---

## 5. Regras de Nomeação (Muito Importante)

* ❌ Não usar acentos
* ❌ Não usar espaços
* ❌ Não repetir nomes de projetos

### Exemplo correto:

```
vicosa_teste.qgs
analise_ambiental.qgs
mapa_clientex.qgs
```

📌 Motivo técnico:

O sistema do QGIS usa o **nome do arquivo** como identificador único do mapa.

---

## 6. Upload do Projeto (Passo a Passo )

### No computador local:

1. Crie uma pasta com o nome do mapa 
2. Coloque o `.qgs` ou `.qgz`  e todos os dados dentro (Caso seja mapa criado no QGIS DESKTOP garanta o topico 4!)
3. Copacte tudo em um .zip

### No servidor (FileBrowser):

1. Acesse o FileBrowser
2. Entre em `/projects`
3. Crie a pasta do mapa
4. Faça upload dos arquivos ou do .zip.

### No QGIS WEB:

1. Acesse o o painel ADMIN.
2. Na aba 'HOME' aperte 'Generate service configuration'
3. Verifique na pagina principal de o mapa aparece em 'theme'

> **Confirmação no Painel:**
> ![Novo mapa aparecendo na interface principal](assets/qwcadmin.png)
> *O novo mapa deve aparecer na aba 'theme' dentro no menu*

> **Acesso ao FileBrowser e Painel ADMIN**
> ![Demonstração](assets/qwcadmin.png)

---

## 7. Automação (QGIS Automator)

O sistema possui um **bot automático** que:

* Detecta upload de `.zip` ou `.qgz`
* Extrai o conteúdo
* Converte `.qgz → .qgs`
* Ajusta permissões (`chmod 777`)

---

## 8. Boas Práticas 

✔ Sempre usar caminhos relativos
✔ Sempre criar uma pasta por mapa
✔ Evitar acentos e espaços
✔ Usar nomes únicos
✔ Subir apenas arquivos finais (sem ZIP desnecessário)

---

