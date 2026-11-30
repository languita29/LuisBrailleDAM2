package com.example.tarea1

import android.annotation.SuppressLint
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarColors
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.tarea1.ui.theme.Tarea1Theme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            Tarea1Theme {
                MiScaffold()
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@SuppressLint("UnusedMaterial3ScaffoldPaddingParameter")
@Composable
fun MiScaffold() {
    Scaffold(
        modifier = Modifier.fillMaxSize(),
        topBar = {
            TopAppBar(
                title = {
                    Text("Demo TextView")
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = Color.Blue,
                    titleContentColor = Color.White
                )
            )
        }
    ) { innerPadding ->
        Column(
        ) {
            Text(
                text = "Ejemplo",
                modifier = Modifier
                    .padding(innerPadding)
                    .fillMaxWidth(),
                fontWeight = FontWeight.Bold,
                fontFamily = FontFamily.Serif,
                textAlign = TextAlign.Center,
                style = MaterialTheme.typography.headlineLarge,

                )
            Text(
                text = "1.Cambiar color",
                modifier = Modifier.padding(10.dp),
                style = MaterialTheme.typography.headlineLarge

            )
            Text(
                text = "Texto color verde azulado",
                color = com.example.tarea1.ui.theme.Aqua,

                )
            Text(
                text = "2.Cambiar Tamaño",
                modifier = Modifier.padding(10.dp),
                style = MaterialTheme.typography.headlineLarge

            )
            Text(
                text = "Tamaño de 14sp",
                fontSize = 14.sp

            )
            Text(
                text = "Tamaño de 16sp",
                fontSize = 16.sp

            )
            Text(
                text = "Tamaño de 20sp",
                fontSize = 20.sp
            )
            Text(
                text = "Tamaño de 24sp",
                fontSize = 24.sp

            )
            Text(
                text = "3.Cambiar estilo de fuente",
                modifier = Modifier.padding(10.dp),
                style = MaterialTheme.typography.headlineLarge

            )
            Text(
                text = "Estilo normal"
            )
            Text(
                text = "Estilo negrita",
                fontWeight = FontWeight.Bold
            )
            Text(
                text = "Estilo negrita",
                fontStyle = FontStyle.Italic
            )
            Text(
                text = "Estilo cursiva y negrita",
                fontWeight = FontWeight.Bold,
                fontStyle = FontStyle.Italic

            )
            Text(
                    text = "4.Cambiar tipo de fuente",
            modifier = Modifier.padding(10.dp),
            style = MaterialTheme.typography.headlineLarge

            )
            Text(
                text = "Tipo de fuente sans",
                fontFamily = FontFamily.SansSerif
            )
            Text(
                text = "Tipo de fuente serif",
                fontFamily = FontFamily.Serif
            )
            Text(
                text = "Tipo de fuente monoespace",
                fontFamily = FontFamily.Monospace
            )
            Text(
                text = "5.Convertir urls en links",
                modifier = Modifier.padding(10.dp),
                style = MaterialTheme.typography.headlineLarge

            )

            val context = LocalContext.current
            Text(
                text = "https://developer.android.com",
                modifier = Modifier.clickable {
                    // 2. Dentro del click usas la variable 'context' (que ya no es llamada @Composable)
                    val intent =
                        Intent(Intent.ACTION_VIEW, Uri.parse("https://developer.android.com"))
                    context.startActivity(intent)
                },
                textDecoration = TextDecoration.Underline,
                color = Color.Blue
            )




        }

    }
}

@Preview(showBackground = true)
@Composable
fun MiScaffoldPreview() {
    Tarea1Theme {
        MiScaffold()
    }
}