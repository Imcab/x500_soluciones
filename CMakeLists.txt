cmake_minimum_required(VERSION 3.8)
project(x500_soluciones)

if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()

find_package(ament_cmake REQUIRED)
find_package(rclcpp REQUIRED)
find_package(px4_msgs REQUIRED)
find_package(sensor_msgs REQUIRED)
find_package(x500_retos REQUIRED)   # px4_link.hpp, los mensajes ArUco y los mundos
find_package(cv_bridge REQUIRED)
find_package(OpenCV REQUIRED COMPONENTS core imgproc aruco)

# src/ lo genera tools/generar.py desde master/: editar master/, no src/.
set(NODES
  estrella_show
  inspeccion_pilar
  entrega_domicilio
  guardian_geocerca
  vuelo_prueba
  cruzar_cueva
  detector_aruco
  caza_objetivo
  estacion_carga
)

foreach(node ${NODES})
  add_executable(${node} src/${node}.cpp)
  target_compile_features(${node} PUBLIC cxx_std_17)
  ament_target_dependencies(${node} rclcpp px4_msgs sensor_msgs x500_retos)
  install(TARGETS ${node} DESTINATION lib/${PROJECT_NAME})
endforeach()
ament_target_dependencies(detector_aruco cv_bridge)
target_link_libraries(detector_aruco ${OpenCV_LIBS})

ament_package()
