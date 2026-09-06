#!/bin/bash
source ./global.sh
db_name=$1
table_name=$2

options() {
    echo "you r editing in $table_name table"

    Edit_options=(
        "Insert"
        "Delete-row" 
        "Edit-value"
        # "Add-column" 
        # "Delete-column" 
        "Get-back"
        )

    select option in ${Edit_options[*]}
    do  
        case $option in 
            "Insert")
                echo "-----------------------"
                insert;;
            "Delete-row")
                echo "-----------------------"
                delete_row;;
            "Edit-value")
                edit_value;;
            # "Add-column")
            #     insert_into_table;;
            # "Delete-column")
            #     ./delete_from_table;;
            "Get-back")
                echo -e "exited table \n------------------"
                exit;;
            *)
                echo -e "---------------------- \n${BRed}invalid option, fk off${Color_Off} \n---------------------- \n"
                options;;
        esac
    done
}

insert() {

    # values 

    read -p "insert values ($(head -1 ./DB/$db_name/$table_name | cut -d ',' -f2- )): " t_values
    values=$(echo $t_values | sed 's/ /,/g')
    tmp1=($(head -1 ./DB/$db_name/$table_name | cut -d ',' -f2- | sed 's/,/ /g'))
    tmp2=($t_values)
    echo $t_values
    if [[ ${#tmp1[@]} -lt ${#tmp2[@]} ]]; then
        echo -e "${BRed}input values r more than table columns (you can isert only ${#tmp1[@]} values in this table)${Color_Off} \n----------------------"
        options
    fi

    # file write

    max=$(awk -F ',' '{print $1}' ./DB/$db_name/$table_name | grep -v "^id" | sort -n | tail -1)
    echo "$(( 1+max )),$values" >> ./DB/$db_name/$table_name
    echo -e "${BGreen}data inserted into $table_name${Color_Off} \n----------------------"
    options
}

delete_row() {
    read -p "enter raw id you want to delete: " id
    line=$(cat ./DB/$db_name/$table_name | grep -w "$id")
    if [[ x"${line}" != "x" ]]; then
        sed -i "/$line/d" ./DB/$db_name/$table_name
        echo -e "${BGreen}line deleted ($line)${Color_Off} \n----------------------"
        options
    else
        echo -e "${BRed}no rows exists with this id  ${Color_Off}\n----------------------"
        options
    fi
}

edit_value() {
    read -p "enter val u want to edit ( <val>:<replacement> ) " val
    replacement=$(echo $val | awk -F : '{print $2}')
    val=$(echo $val | awk -F : '{print $1}')
    if [[ x"$(cat ./DB/$db_name/$table_name | grep $val)" != "x"   ]]; then
        sed -i "s/$val/$replacement/" ./DB/$db_name/$table_name
        echo -e "${BGreen}value edited!${Color_Off}\n----------------------"
        options
    else
        echo -e "${BRed}this value doesn't exist${Color_Off}\n----------------------"
        options
    fi
}


options
