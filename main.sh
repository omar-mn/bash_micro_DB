#!/bin/bash
source ./global.sh

options() {
    echo "DB manage..."

    DB_options=(
        "Create-DB" 
        "Delete-DB" 
        "List-DB" 
        "Connect-to-DB" 
        "Exit"
        )

    select option in ${DB_options[*]}
    do
        case $option in
            "Create-DB")
                echo "-----------------------"
                create_db;;
            "Delete-DB")
                echo "-----------------------"
                delete_db;;
            "List-DB")
                echo "-----------------------"
                echo -e "ALL-DBs: \n$(ls ./DB) \n-----------------------"
                options;;
            "Connect-to-DB")
                echo "-----------------------"
                connect_to_db;;
            "Exit")
                exit 0;;
            *)
                echo -e "---------------------- \ninvalid option, fk off \n---------------------- \n"
                ./main.sh;;
        esac
    done
}

create_db() {
    read -p "enter DB name (starts with a letter): " db_name

    if start_letter $db_name; then
        if db_exist $db_name; then
                echo -e "this DB already exists \n----------------------"
                options
            else
                mkdir ./DB/$db_name
                echo -e "$dbname DB created, yeppii \n----------------------"
                options
        fi
    else
        echo -e "the DB name must start with a letter!\n----------------------"
        create_db
    fi
}

delete_db() {
    read -p "enter DB name you want to delete: " db_name

    if db_exist $db_name; then
        rm -rf ./DB/$db_name
        echo -e "$db_name deleted successfuly! \n----------------------"
        options
    else
        echo -e "no DBS exists with this name \n----------------------"
        options
    fi
}

connect_to_db() {
    read -p "enter DB name: " db_name
    echo "----------------------"

    if db_exist $db_name; then
        ./table.sh $db_name
        options
    else   
        echo -e "no DBS exists with this name \n----------------------"
        options
    fi
}

options