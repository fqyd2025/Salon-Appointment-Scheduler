#!/bin/bash

# 连接到数据库
PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

# 显示欢迎信息
echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo "Welcome to My Salon, how can I help you?"

# 显示服务列表函数
DISPLAY_SERVICES() {
  # 查询所有服务
  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")
  echo "$SERVICES" | while IFS="|" read SERVICE_ID NAME
  do
    echo "$SERVICE_ID) $NAME"
  done
}

# 主菜单函数
MAIN_MENU() {
  # 显示服务列表
  DISPLAY_SERVICES
  
  # 读取用户选择的服务ID
  read SERVICE_ID_SELECTED
  
  # 检查服务是否存在
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
  
  # 如果服务不存在，重新显示菜单
  if [[ -z $SERVICE_NAME ]]
  then
    echo -e "\nI could not find that service. What would you like today?"
    MAIN_MENU
  else
    # 服务存在，继续预约流程
    SCHEDULE_APPOINTMENT
  fi
}

# 预约函数
SCHEDULE_APPOINTMENT() {
  # 获取电话号码
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  
  # 查询客户是否存在
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
  
  # 如果客户不存在
  if [[ -z $CUSTOMER_NAME ]]
  then
    # 获取新客户姓名
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    
    # 插入新客户
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
  fi
  
  # 获取客户ID
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  
  # 获取预约时间
  echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
  read SERVICE_TIME
  
  # 插入预约记录
  INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
  
  # 输出确认信息
  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}

# 启动主菜单
MAIN_MENU