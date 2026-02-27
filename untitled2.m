% Under water image enhancement

clc;
clear all;
close all force;

fileName = uigetfile('*.*');
enhancer = UnderwaterImageEnhancer(fileName);
enhancer = enhancer.preprocess();
enhancer = enhancer.localEnhancement();
enhancer = enhancer.finalEnhancement();
% enhancer.saveResult('enhanced_underwater.jpg');