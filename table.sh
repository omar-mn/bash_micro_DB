#!/bin/bash
source ./global.sh
db_name=$1

options() {
    
    echo "you are managing $db_name DB"

    Table_options=(
        "Create-table" 
        "Delete-table" 
        "List-tables"
        "Edit-table"
        "Select-query" 
        "Get-back"
        )

    select option in ${Table_options[*]}
    do  
        case $option in 
            "Create-table")
                echo "-----------------------"
                create_table;;
            "Delete-table")
                echo "-----------------------"
                delete_table;;
            "List-tables")
                echo "-----------------------"
                echo -e "ALL-Tabels (${UGreen}$db_name${Color_Off}): \n${BBlue}$(ls ./DB/$db_name)${Color_Off} \n-----------------------"
                options;;
            "Edit-table")
                edit_table;;
            "Select-query")
                select_query;;
            "Get-back")
                echo -e "exited DB \n------------------"
                exit;;
            *)
                echo -e "---------------------- \n${BRed}invalid option, fk off${Color_Off} \n---------------------- \n"
                options;;
        esac
    done
}

create_table() {
    read -p "enter table name (starts with a letter): " table_name

    if start_letter $table_name; then
        if table_exist $db_name $table_name; then
                echo -e "${BRed}this table already exists${Color_Off} \n----------------------"
                options
            else
                read -p "insert table fields (EX: first_name last_name ,....): " fields
                t_fields=$(echo $fields | sed 's/ /,/g')
                table_fields="id,$t_fields"
		echo $table_fields

                if is_repeated_columns table_fields; then
                    echo -e "${BRed}field names can't be rebeated, choose a uniqe name for each column${Color_Off} \n----------------------"
                    options
                fi

                echo ${table_fields[@]} > ./DB/$db_name/$table_name
                echo -e "${BGreen}$table_name table created, yeppii!!${Color_Off} \n----------------------"
                options
        fi
    else
        echo -e "${BRed}the table name must start with a letter!${Color_Off}\n----------------------"
        create_table
    fi
}

delete_table() {
    read -p "enter table name you want to delete: " table_name

    if table_exist $db_name $table_name; then
        rm ./DB/$db_name/$table_name
        echo -e "${BGreen}$table_name deleted successfuly!${Color_Off} \n----------------------"
        options
    else
        echo -e "${BRed}no tables exists with this name${Color_Off} \n----------------------"
        options
    fi
}

edit_table() {
    read -p "enter table name: " table_name
    echo "----------------------"

    if table_exist $db_name $table_name; then
        ./rows.sh $db_name $table_name
        options
    else   
        echo -e "${BRed}no tables exists with this name${Color_Off} \n----------------------"
        options
    fi
}

select_query() {
    read -p "enter table name you want to apply query: " table_name

    if table_exist $db_name $table_name; then
        # read -p "enter columns u want to display ($(head -1 ./DB/$db_name/$table_name | cut -d ' ' -f2- )): " columns

        echo -e "----------------------"
        cat ./DB/$db_name/$table_name | csvlook | grep -v Error
        echo -e "----------------------"
        options
    else
        echo -e "${BRed}no tables exists with this name${Color_Off} \n----------------------"
        options
    fi
}

options
