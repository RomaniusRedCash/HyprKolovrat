#include <iostream>
#include <fstream>
#include <thread>
#include <csignal>
#include <string>
#include <vector>

static const char path[]="/proc/stat";
static std::fstream proc_file(path, std::ios::in);

struct proc_data {
    size_t user,nice,system,idle,iowait,irq,softirq,steal;
    proc_data operator-(proc_data& a) {
        return {user-a.user, nice-a.nice, system-a.system, idle-a.idle, iowait-a.iowait, irq-a.irq, softirq-a.softirq, steal-a.steal};
    }
};
static std::vector<proc_data> v_data1, v_data2;

std::vector<proc_data> parce_data(){
    std::vector<proc_data> v_data;
    std::string buffer;
    while(proc_file>>buffer) {
        if (buffer == "intr") break;
        if (buffer.rfind("cpu", 0) != 0) continue;
        v_data.push_back({0,0,0,0,0,0,0,0});
        proc_data& now_data = v_data.back();
        proc_file>>now_data.user>>now_data.nice>>now_data.system>>now_data.idle>>now_data.iowait>>now_data.irq>>now_data.softirq>>now_data.steal;
    }
    proc_file.clear();
    proc_file.seekg(0, std::ios::beg);
    return v_data;
}
std::vector<uint8_t> parce_usage(){
    std::vector<uint8_t> v_out;
    if (v_data1.empty()) {
        v_data1 = parce_data();
        std::this_thread::sleep_for(std::chrono::seconds(1));
    } else v_data1 = v_data2;
    v_data2 = parce_data();
    uint8_t size = std::min(v_data1.size(), v_data2.size());
    static std::vector<proc_data> v_data;
    v_data.resize(v_data1.size());
    for(uint8_t i = 0; i < size; i++)
        v_data[i] = v_data2[i]-v_data1[i];
    for (proc_data& prc : v_data) {
        prc.idle+=prc.iowait;
        prc.user+=prc.nice+prc.system+prc.irq+prc.softirq+prc.steal;
        v_out.push_back(double(prc.user)/(prc.user+prc.idle)*100);
    }
    return v_out;
}

int main() {
    while (true) {
        for (uint8_t i : parce_usage())
            std::cout<<int(i)<<' ';
        std::cout<<std::endl;
        std::this_thread::sleep_for(std::chrono::seconds(1));
    }
    proc_file.close();
    return 0;
}
