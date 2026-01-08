#!/bin/bash

# Instala dependências
apk add --no-cache inotify-tools unzip bash

echo "--- QGIS Automator v4: Monitoramento Robusto ---"

# Inicia o monitoramento
inotifywait -m -r -e close_write -e moved_to --format '%w%f' /srv/projects | while read file; do
    
    # -----------------------------------------------------------
    # Verifica se o arquivo ainda existe antes de tentar mexer nele.
    # Isso evita erros quando o inotify gera eventos duplicados
    # ou quando processamos arquivos temporários.
    # -----------------------------------------------------------
    if [ ! -f "$file" ]; then
        continue
    fi

    # Ignora arquivos ocultos ou temporários do sistema
    if [[ "$file" == *"/.goutputstream"* ]] || [[ "$file" == *".tmp"* ]]; then continue; fi

    DIR=$(dirname "$file")

    # --- CASO 1: ARQUIVO .ZIP ---
    if [[ "$file" == *.zip ]]; then
        echo "[ZIP DETECTADO]: $file"
        
        # Pequena pausa para garantir que o arquivo não está bloqueado
        sleep 0.5
        
        # Tenta descompactar
        unzip -o "$file" -d "$DIR"
        
        # Verifica se o unzip deu certo
        if [ $? -eq 0 ]; then
            echo "   -> Sucesso. Removendo ZIP original..."
            rm "$file"
            chmod -R 777 "$DIR"
        else
            # Se falhou, verificamos se o arquivo ainda existe antes de reclamar
            if [ -f "$file" ]; then
                echo "   -> Erro ao descompactar ou arquivo inválido."
            fi
        fi

    # --- CASO 2: ARQUIVO .QGZ ---
    elif [[ "$file" == *.qgz ]]; then
        echo "[QGZ DETECTADO]: $file"
        
        # Define nome temporário
        FILENAME=$(basename "$file" .qgz)
        TEMP_ZIP="$DIR/$FILENAME.temp_convert.zip"
        
        sleep 0.5

        # Renomeia para .zip para extração
        # Usamos um nome 'feio' (.temp_convert) para diferenciar
        mv "$file" "$TEMP_ZIP"
        
        echo "   -> Extraindo QGS..."
        unzip -o "$TEMP_ZIP" -d "$DIR"
        
        if [ $? -eq 0 ]; then
            # Remove o zip temporário
            rm "$TEMP_ZIP"
            chmod -R 777 "$DIR"
            echo "   -> Conversão QGZ -> QGS concluída."
        else
            echo "   -> Falha na conversão."
            # Tenta restaurar o nome original se falhar
            mv "$TEMP_ZIP" "$file" 2>/dev/null
        fi
    fi
done