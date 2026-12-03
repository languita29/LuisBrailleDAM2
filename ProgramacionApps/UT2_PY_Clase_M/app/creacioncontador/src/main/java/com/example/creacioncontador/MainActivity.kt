package com.example.creacioncontador

import android.R
import android.os.Bundle
import android.util.Log
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Outline
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.creacioncontador.ui.theme.UT2_PY_Clase_MTheme
import org.w3c.dom.Text
//Vida de la app
//Girar la pantalla = onPause -> onStop -> onDestroy -> onCreate -> onStart -> onResume
//Inicio y volver = onPause -> onStop -> onRestart -> onStart -> onResume
// Recientes otra app y volver = onPause -> onStop -> onRestart ->onStart ->onResume
//apagar y encender   =   onPause -> onStop -> onRestart ->onStart ->onResume
//El que se destruye es al girare la panatalla por el onDestroy y con la variable remember se vuelve el valor al por defecto
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        Log .d("Ciclo-Lucia","onCreate")
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            UT2_PY_Clase_MTheme {
                PantallaContador()
            }
        }
    }

    override fun onStart() {
        Log .d("Ciclo-Lucia","onStart")
        super.onStart()
    }

    override fun onStop() {
        Log .d("Ciclo-Lucia","onStop")
        super.onStop()
    }

    override fun onPause() {
        Log .d("Ciclo-Lucia","onPause")
        super.onPause()
    }

    override fun onResume() {
        Log .d("Ciclo-Lucia","onResume")
        super.onResume()
    }

    override fun onDestroy() {
        Log .d("Ciclo-Lucia","onDestroy")
        super.onDestroy()
    }

    override fun onRestart() {
        Log .d("Ciclo-Lucia","onRestart")
        super.onRestart()
    }

}


@Composable
fun PantallaContador() {
    var  contadoSumar by rememberSaveable { mutableStateOf(0) }
    var pulsaciones by rememberSaveable { mutableStateOf(0) }
    Scaffold(
        modifier = Modifier.fillMaxSize( )
    ) {innerPadding ->
        Column(
            modifier = Modifier.padding(innerPadding)
        ) {
            Text(
                modifier = Modifier.fillMaxWidth().padding(10.dp),
                text ="Contador de Lucia.A",
                textAlign = TextAlign.Center,
                style = MaterialTheme.typography.titleLarge,

            )
            Text(
                modifier = Modifier.fillMaxWidth().padding(10.dp),
                textAlign = TextAlign.Center,
                color=if(contadoSumar<0) MaterialTheme.colorScheme.error else Color.Black,
                fontSize = 50.sp,
                style = MaterialTheme.typography.titleLarge,
                text="$contadoSumar",

            )
            Row(
                modifier = Modifier.fillMaxWidth().padding(10.dp),
                horizontalArrangement = Arrangement.Center,
            ) {
                Button(

                    colors = ButtonDefaults.buttonColors(),
                    onClick = {
                        contadoSumar--
                        pulsaciones++
                    }
                ) {
                    Text("Restar")
                }
                Button(
                    modifier = Modifier.padding(start = 5.dp),
                    colors = ButtonDefaults.buttonColors(),
                    onClick = {
                        contadoSumar++
                        pulsaciones++
                    }
                ) {
                    Text("Sumar")

                }
            }
            OutlinedButton(
                modifier = Modifier.align(Alignment.CenterHorizontally),
                onClick ={
                    contadoSumar=0
                }
            ) {
                Text("Reiniciar")
            }
            Text(
                modifier = Modifier.fillMaxWidth(),
                textAlign = TextAlign.Center,
                text = "Pulsaciones de Lucia A:$pulsaciones"
            )
        }

    }
}

@Preview(showBackground = true)
@Composable
fun GreetingPreview() {
    UT2_PY_Clase_MTheme {
        PantallaContador()
    }
}