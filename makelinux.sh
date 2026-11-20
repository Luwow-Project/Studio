cmake . -B lbuild -DCMAKE_BUILD_TYPE=MinSizeRel
cmake --build lbuild --config MinSizeRel -j $(nproc)
