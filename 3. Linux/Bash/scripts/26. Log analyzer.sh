#!/usr/bin/env bash

logs_file="files/app.log"

err_count=$(cat logs_file | grep -c ERROR)
fatal_count=$(cat logs_file | grep -c FATAL)
exception_count=$(cat logs_file | grep -c Exception)