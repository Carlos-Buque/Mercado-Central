package mz.isctem.BackEnd_Sgmc;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

import java.util.TimeZone;

@SpringBootApplication
public class BackEndSgmcApplication {
	public static void main(String[] args) {
		TimeZone.setDefault(TimeZone.getTimeZone("UTC"));
		SpringApplication.run(BackEndSgmcApplication.class, args);
	}

}

//http://localhost:5173/,http://127.0.0.1:5173,http://localhost:3000,http://127.0.0.1:3000
