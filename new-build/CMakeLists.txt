cmake_minimum_required(VERSION 3.20)

# This is the main CMakeLists.txt file for the ngen project. It sets up the build environment and includes necessary configurations.

project("Ngen")

file(APPEND "${CMAKE_BINARY_DIR}/setup_env.sh" "")

# search for Boost libraries using the custom FindBoostNgen.cmake module
#include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/FindBoostNgen.cmake)

# search for the SQLite3 library using the custom FindSQLite3Ngen.cmake module
#include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/FindSQLite3Ngen.cmake)

# search for the HDF5 library using the custom FindHDF5Ngen.cmake module
#include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/FindHDF5Ngen.cmake)

# search for the NetCDF library using the custom FindNetCDFNegn.cmake module
include(${CMAKE_CURRENT_SOURCE_DIR}/cmake/FindNetCDFNegn.cmake)
