# GarageLog

Diário de bordo digital e offline desenvolvido em **Flutter** para registrar, organizar e consultar o histórico de manutenções automotivas.

**Instituição:** Fatec Jacareí – Programação para Dispositivos Móveis II (5º DSM – 2026/2)  
**Professor:** Arley Ferreira de Souza  
**Membros:** Breno de Luca Boff e Pedro Henrique Prado

---

## Sobre o Projeto

Proprietários de veículos — especialmente entusiastas e mecânicos de fim de semana (DIY) — frequentemente perdem o controle de datas, quilometragens e custos de peças ou serviços realizados. O **GarageLog** funciona como um "caderno de serviço" de bolso, 100% offline, permitindo gerenciar o histórico completo de manutenções do veículo com operações CRUD.

---

## Funcionalidades (MVP)

- **Cadastro do Veículo:** registro e edição de Modelo e Ano (ex.: *Fiat Palio, 2000*).
- **Tela 1 – Dashboard (Home):**
  - Cabeçalho com nome do aplicativo e identificação do veículo cadastrado.
  - Card de resumo exibindo o **Total investido** (`R$`) e a quantidade de serviços registrados.
  - Timeline (`ListView`) ordenada da manutenção mais recente para a mais antiga.
  - Botão flutuante (`FloatingActionButton`) para adicionar um novo registro.

<div align="center">
<img src="screenshots/tela1.png" alt="Tela 1 – Dashboard (Home)" width="300" align="center"/>
</div>

- **Tela 2 – Formulário de Serviço (Create / Update):**
  - Campos para **Nome do serviço**, **Categoria** (`DropdownButtonFormField`), **Data** (`DatePicker` em `pt_BR`), **Km atual**, **Custo (R$)** e **Observações**.
  - Validações de formulário e suporte tanto para criação quanto para edição.

<div align="center">
<img src="screenshots/tela2.png" alt="Tela 2 – Formulário de Serviço (Create / Update)" width="300" align="center"/>
</div>

- **Tela 3 – Detalhes da Manutenção (Read / Delete):**
  - Visualização completa dos dados cadastrados.
  - Ações na `AppBar` com ícone de lápis (**Editar**) e ícone de lixeira (**Excluir** com diálogo de confirmação).

<div align="center">
<img src="screenshots/tela3.png" alt="Tela 3 – Detalhes da Manutenção (Read / Delete)" width="300" align="center"/>
</div>

---

## Stack Tecnológica

- **Framework / Linguagem:** Flutter / Dart
- **Armazenamento Local (Offline):** Hive (`hive` + `hive_flutter`)
- **Gerenciamento de Estado:** Provider (`provider`) + `ChangeNotifier`
- **Formatação e Localização:** `intl` + `flutter_localizations` (`pt_BR`)
- **Interface:** Material Design 3 nativo

---

## Estrutura de Pastas

```text
garagelog/
├── pubspec.yaml
├── README.md
└── lib/
    ├── main.dart
    ├── models/
    │   ├── maintenance_record.dart
    │   └── vehicle.dart
    ├── repositories/
    │   ├── maintenance_repository.dart
    │   ├── hive_maintenance_repository.dart
    │   ├── vehicle_repository.dart
    │   └── hive_vehicle_repository.dart
    ├── controllers/
    │   └── dashboard_controller.dart
    ├── screens/
    │   ├── dashboard_screen.dart
    │   ├── maintenance_form_screen.dart
    │   └── maintenance_detail_screen.dart
    └── widgets/
        ├── vehicle_header_card.dart
        ├── vehicle_form_dialog.dart
        ├── total_investment_card.dart
        └── maintenance_list_tile.dart
```

---

## Como Executar o Projeto

1. Crie a estrutura nativa do projeto Flutter em uma pasta local:
   ```bash
   flutter create garagelog
   cd garagelog
   ```
2. Substitua o arquivo `pubspec.yaml` e a pasta `lib/` pelos arquivos deste repositório/pacote.
3. Instale as dependências:
   ```bash
   flutter pub get
   ```
4. Execute o aplicativo no emulador Android, dispositivo físico ou navegador:
   ```bash
   flutter run
   ```
