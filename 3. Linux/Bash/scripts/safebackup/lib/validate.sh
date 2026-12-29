#!/usr/bin/env bash

is_positive_int (){
    [[ "${1:-}" =~ ^[1-9][0-9]*$ ]]
}
