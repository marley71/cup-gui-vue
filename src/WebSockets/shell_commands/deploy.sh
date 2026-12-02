#!/bin/bash

### variabili da settare come env nel comando
#LARAVEL_DIR = directory applicazione laravel
#CRUD_DIR = directory main dell'interfaccia esempio resources/roma-vue-4.0.0
echo "LARAVEL_DIR $LARAVEL_DIR";
echo "PHP_BIN $PHP_BIN";

if [ -z "$1" ]
then
      echo "publish application"
      cd ..
      sh publish.sh
else
      #echo "\$1 command"
      case $1 in
         translate)
            echo "translate "
            cd $LARAVEL_DIR
            $PHP_BIN artisan translations
            #echo "put translations in $APPLICATION_PATH/assets/"
            echo  "put translations in $CLIENT_DIR/src/application/assets/"
            #mv public/js/*-translations.json "$APPLICATION_PATH/assets/"
            mv public/js/*-translations.json "$CLIENT_DIR/src/application/assets/"
            ;;
         templates)
            echo "generating template"
            cd $CRUD_DIR
            echo "call sass application dir $CLIENT_DIR"
            sass "$CLIENT_DIR/public/layout/css"
            sass "$CLIENT_DIR/public/theme"
            ;;
        publish)
            echo "publish application in $CLIENT_DIR"
            cd $CLIENT_DIR
            sh publish.sh
            ;;
        create-android-app)
            echo "create android app in $CLIENT_DIR"
            cd $CLIENT_DIR
            bash create-android-app.sh
            ;;
        create-ios-app)
            echo "create ios app in $CLIENT_DIR"
            cd $CLIENT_DIR
            bash create-ios-app.sh
            ;;
#         pattern3)
#            Statement(s) to be executed if pattern3 matches
#            ;;
         *)
           echo "($1) non trovato"
           ;;
      esac
fi


