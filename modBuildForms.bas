Attribute VB_Name = "modBuildForms"
Option Compare Database
Option Explicit

'=============================================================================
'  СОЗДАНИЕ ФОРМ ДЛЯ БАЗЫ ITInvent_Lite
'
'  Запуск ОДИН раз: Alt+F11 -> Import File -> этот .bas
'                   Immediate (Ctrl+G):  BuildAllForms  + Enter
'
'  Создаёт 17 форм (по одной на таблицу), привязанных к своим таблицам.
'  Поля выводятся человекочитаемо (имена, а не ID — в базе уже так).
'  Автоинкрементные ключи (AssetID и т.п.) в формы не выводятся.
'
'  После запуска: панель навигации слева (F11) -> группа "Формы".
'  Главная форма — "frmАктивы".
'=============================================================================

Private Const dbBoolean As Integer = 1
Private Const dbMemo As Integer = 12

Private Const acForm As Integer = 2
Private Const acSaveYes As Integer = 1
Private Const acTextBox As Integer = 109
Private Const acCheckBox As Integer = 106
Private Const acLabel As Integer = 100
Private Const acDetail As Integer = 0

Public Sub BuildAllForms()
    On Error GoTo errh

    BuildFormFor "Активы"
    BuildFormFor "Компания"
    BuildFormFor "Расположения"
    BuildFormFor "Производители"
    BuildFormFor "Модели"
    BuildFormFor "Типы"
    BuildFormFor "Статусы"
    BuildFormFor "Сотрудники"
    BuildFormFor "Содержимое"
    BuildFormFor "ТипыДокументов"
    BuildFormFor "Документы"
    BuildFormFor "ПозицииДокумента"
    BuildFormFor "Задачи"
    BuildFormFor "Комментарии"
    BuildFormFor "Фотографии"
    BuildFormFor "Перемещения"
    BuildFormFor "Счётчики"

    MsgBox "Готово! 17 форм созданы." & vbCrLf & vbCrLf & _
           "Нажми F11 -> группа 'Формы' -> открой 'frmАктивы'.", vbInformation, "Формы созданы"
    Exit Sub
errh:
    MsgBox "Ошибка: " & Err.Number & " " & Err.Description, vbCritical, "BuildAllForms"
End Sub

Private Sub BuildFormFor(tblName As String)
    Dim frm As Object
    Dim oldName As String
    Dim frmFinal As String
    frmFinal = "frm" & tblName

    On Error Resume Next
    DoCmd.DeleteObject acForm, frmFinal
    On Error GoTo 0

    Set frm = CreateForm
    oldName = frm.Name
    frm.RecordSource = tblName
    frm.Caption = tblName
    frm.DefaultView = 0

    Dim td As Object
    Dim f As Object
    Dim y As Long
    y = 200

    Set td = CurrentDb.TableDefs(tblName)
    For Each f In td.Fields
        If (f.Attributes And 16) = 0 Then
            AddFieldControl frm.Name, f, y
            y = y + 480
        End If
    Next f

    DoCmd.Close acForm, frm.Name, acSaveYes
    DoCmd.Rename frmFinal, acForm, oldName
End Sub

Private Sub AddFieldControl(frmName As String, f As Object, y As Long)
    Dim ctl As Object
    Dim lbl As Object
    Dim h As Long

    If f.Type = dbBoolean Then
        ' галочка
        Set ctl = CreateControl(frmName, acCheckBox, acDetail, , , 2500, y, 2000, 250)
        ctl.ControlSource = f.Name
    ElseIf f.Type = dbMemo Then
        ' многострочное поле
        Set ctl = CreateControl(frmName, acTextBox, acDetail, , , 2500, y, 5200, 1100)
        ctl.ControlSource = f.Name
    Else
        ' обычное текстовое поле
        Set ctl = CreateControl(frmName, acTextBox, acDetail, , , 2500, y, 4200, 280)
        ctl.ControlSource = f.Name
    End If

    ' подпись
    Set lbl = CreateControl(frmName, acLabel, acDetail, , , 400, y, 1900, 280)
    lbl.Caption = f.Name
End Sub
